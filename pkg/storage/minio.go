package storage

import (
	"bytes"
	"context"
	"fmt"
	"io"
	"mime/multipart"
	"net/http"
	"path"
	"strings"
	"time"

	"lapakita-backend/config"
	"lapakita-backend/pkg/logger"

	"github.com/minio/minio-go/v7"
	"github.com/minio/minio-go/v7/pkg/credentials"
	"go.uber.org/zap"
)

type MinioService struct {
	client     *minio.Client
	bucketName string
	endpoint   string
	appName    string
	useSSL     bool
	log        *logger.Logger
}

func NewMinioService(cfg *config.Config, log *logger.Logger) (*MinioService, error) {
	client, err := minio.New(cfg.MinioEndpoint, &minio.Options{
		Creds:  credentials.NewStaticV4(cfg.MinioAccessKey, cfg.MinioSecretKey, ""),
		Secure: cfg.MinioUseSSL,
	})
	if err != nil {
		log.Error("[MinIO] Failed to initialize MinIO client", zap.Error(err))
		return nil, fmt.Errorf("minio init: %w", err)
	}

	svc := &MinioService{
		client:     client,
		bucketName: cfg.MinioBucketName,
		endpoint:   cfg.MinioEndpoint,
		appName:    strings.ToLower(strings.TrimSpace(cfg.AppName)),
		useSSL:     cfg.MinioUseSSL,
		log:        log,
	}

	ctx := context.Background()
	exists, err := client.BucketExists(ctx, cfg.MinioBucketName)
	if err != nil {
		log.Error("[MinIO] Failed to check bucket existence", zap.Error(err))
		return nil, fmt.Errorf("minio bucket check: %w", err)
	}

	if !exists {
		err = client.MakeBucket(ctx, cfg.MinioBucketName, minio.MakeBucketOptions{})
		if err != nil {
			log.Error("[MinIO] Failed to create bucket", zap.Error(err))
			return nil, fmt.Errorf("minio make bucket: %w", err)
		}

		// Set policy public read agar aset dapat diakses publik oleh browser/FE
		policy := fmt.Sprintf(`{
			"Version": "2012-10-17",
			"Statement": [{
				"Effect": "Allow",
				"Principal": {"AWS": ["*"]},
				"Action": ["s3:GetObject"],
				"Resource": ["arn:aws:s3:::%s/*"]
			}]
		}`, cfg.MinioBucketName)
		_ = client.SetBucketPolicy(ctx, cfg.MinioBucketName, policy)
		log.Info("[MinIO] Bucket created successfully with public-read policy", zap.String("bucket", cfg.MinioBucketName))
	}

	return svc, nil
}

// helperBuildObjectKey menyusun path folder dan file key dengan prefix nama aplikasi dari config
func (s *MinioService) helperBuildObjectKey(folder string, fileName string) string {
	cleanFolder := strings.TrimPrefix(folder, "/")
	if s.appName != "" {
		if cleanFolder == "" {
			cleanFolder = s.appName
		} else {
			cleanFolder = path.Join(s.appName, cleanFolder)
		}
	}
	return path.Join(cleanFolder, fileName)
}

func (s *MinioService) UploadFile(
	ctx context.Context,
	fileHeader *multipart.FileHeader,
	folder string,
) (string, error) {
	file, err := fileHeader.Open()
	if err != nil {
		s.log.Error("[MinIO] Failed to open uploaded file", zap.Error(err))
		return "", fmt.Errorf("open file: %w", err)
	}
	defer file.Close()

	fileData, err := io.ReadAll(file)
	if err != nil {
		return "", fmt.Errorf("read uploaded file: %w", err)
	}

	uploadedBytes, fileName, contentType := PrepareUploadFile(fileData, fileHeader.Filename, folder, fileHeader.Header.Get("Content-Type"))
	objectKey := s.helperBuildObjectKey(folder, fileName)

	_, err = s.client.PutObject(ctx, s.bucketName, objectKey, bytes.NewReader(uploadedBytes), int64(len(uploadedBytes)), minio.PutObjectOptions{
		ContentType: contentType,
	})
	if err != nil {
		s.log.Error("[MinIO] Failed to upload file",
			zap.String("filename", fileHeader.Filename),
			zap.String("key", objectKey),
			zap.Error(err),
		)
		return "", fmt.Errorf("upload minio: %w", err)
	}

	scheme := "http"
	if s.useSSL {
		scheme = "https"
	}
	fileURL := fmt.Sprintf("%s://%s/%s/%s", scheme, s.endpoint, s.bucketName, objectKey)

	s.log.Info("[MinIO] File uploaded successfully",
		zap.String("url", fileURL),
		zap.String("key", objectKey),
	)

	return fileURL, nil
}

// UploadFromURL memproses input gambar (Base64 atau HTTP URL) dan mengunggahnya ke MinIO
func (s *MinioService) UploadFromURL(
	ctx context.Context,
	imageSource string,
	fileName string,
	folder string,
) (string, error) {
	var fileData []byte
	var sourceContentType string

	// 1. Jika input berupa string Base64
	if strings.HasPrefix(imageSource, "data:image") || (!strings.HasPrefix(imageSource, "http://") && !strings.HasPrefix(imageSource, "https://")) {
		decodedBytes, contentType, err := DecodeUploadSource(imageSource)
		if err != nil {
			s.log.Error("[MinIO] Failed to decode base64 or data URL", zap.Error(err))
			return "", err
		}
		fileData = decodedBytes
		sourceContentType = contentType
	} else {
		// 2. Jika input berupa URL HTTP/HTTPS
		req, err := http.NewRequestWithContext(ctx, http.MethodGet, imageSource, nil)
		if err != nil {
			s.log.Error("[MinIO] Failed to create HTTP request", zap.Error(err))
			return "", fmt.Errorf("create http request: %w", err)
		}

		req.Header.Set("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36")

		httpResp, err := http.DefaultClient.Do(req)
		if err != nil {
			s.log.Error("[MinIO] Failed to download image from URL",
				zap.String("url", imageSource),
				zap.Error(err),
			)
			return "", fmt.Errorf("download image from url: %w", err)
		}
		defer httpResp.Body.Close()

		if httpResp.StatusCode != http.StatusOK {
			s.log.Error("[MinIO] Download image failed with non-200 status",
				zap.String("url", imageSource),
				zap.Int("status_code", httpResp.StatusCode),
			)
			return "", fmt.Errorf("download image failed with status: %s", httpResp.Status)
		}

		fileData, err = io.ReadAll(httpResp.Body)
		if err != nil {
			return "", fmt.Errorf("read image or file from url: %w", err)
		}
		sourceContentType = httpResp.Header.Get("Content-Type")
	}

	uploadedBytes, fileName, contentType := PrepareUploadFile(fileData, fileName, folder, sourceContentType)
	objectKey := s.helperBuildObjectKey(folder, fileName)

	// 3. Eksekusi Upload ke MinIO
	_, err := s.client.PutObject(ctx, s.bucketName, objectKey, bytes.NewReader(uploadedBytes), int64(len(uploadedBytes)), minio.PutObjectOptions{
		ContentType: contentType,
	})
	if err != nil {
		s.log.Error("[MinIO] Failed to upload stream to MinIO",
			zap.String("filename", fileName),
			zap.String("key", objectKey),
			zap.Error(err),
		)
		return "", fmt.Errorf("upload to minio: %w", err)
	}

	scheme := "http"
	if s.useSSL {
		scheme = "https"
	}
	fileURL := fmt.Sprintf("%s://%s/%s/%s", scheme, s.endpoint, s.bucketName, objectKey)

	s.log.Info("[MinIO] Image uploaded successfully from URL/Base64",
		zap.String("url", fileURL),
		zap.String("key", objectKey),
	)

	return fileURL, nil
}

func (s *MinioService) GetPresignedURL(ctx context.Context, objectName string, expiry time.Duration) (string, error) {
	presignedURL, err := s.client.PresignedGetObject(ctx, s.bucketName, objectName, expiry, nil)
	if err != nil {
		s.log.Error("[MinIO] Failed to generate presigned URL", zap.String("object_name", objectName), zap.Error(err))
		return "", fmt.Errorf("presigned url: %w", err)
	}
	return presignedURL.String(), nil
}

func (s *MinioService) DeleteFile(ctx context.Context, objectName string) error {
	err := s.client.RemoveObject(ctx, s.bucketName, objectName, minio.RemoveObjectOptions{})
	if err != nil {
		s.log.Error("[MinIO] Failed to remove object", zap.String("object_name", objectName), zap.Error(err))
		return fmt.Errorf("delete file: %w", err)
	}
	s.log.Info("[MinIO] File deleted successfully", zap.String("object_name", objectName))
	return nil
}
