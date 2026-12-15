package storage

import (
	"bytes"
	"encoding/base64"
	"fmt"
	"image"
	_ "image/gif"
	"image/jpeg"
	_ "image/png"
	"mime"
	"net/http"
	"net/url"
	"path"
	"strings"

	"golang.org/x/image/draw"
)

type ImageProfile struct {
	MaxDimension int
	Quality      int
}

func imageProfileForFolder(folder string) ImageProfile {
	switch {
	case strings.Contains(folder, "/avatars"):
		return ImageProfile{MaxDimension: 512, Quality: 85}
	case strings.Contains(folder, "/documents") || strings.Contains(folder, "/legals"):
		return ImageProfile{MaxDimension: 2400, Quality: 90}
	default:
		return ImageProfile{MaxDimension: 1600, Quality: 85}
	}
}

func OptimizeImageBytes(input []byte, profile ImageProfile) ([]byte, error) {
	imageData, _, err := image.Decode(bytes.NewReader(input))
	if err != nil {
		return nil, fmt.Errorf("decode image: %w", err)
	}
	imageData = resizeImage(imageData, profile.MaxDimension)

	var output bytes.Buffer
	if err := jpeg.Encode(&output, imageData, &jpeg.Options{Quality: profile.Quality}); err != nil {
		return nil, fmt.Errorf("encode jpeg: %w", err)
	}
	return output.Bytes(), nil
}

func resizeImage(source image.Image, maxDimension int) image.Image {
	width := source.Bounds().Dx()
	height := source.Bounds().Dy()
	if maxDimension <= 0 || (width <= maxDimension && height <= maxDimension) {
		return source
	}

	scale := float64(maxDimension) / float64(width)
	if height > width {
		scale = float64(maxDimension) / float64(height)
	}
	newWidth := int(float64(width) * scale)
	newHeight := int(float64(height) * scale)
	resized := image.NewRGBA(image.Rect(0, 0, newWidth, newHeight))
	draw.CatmullRom.Scale(resized, resized.Bounds(), source, source.Bounds(), draw.Over, nil)
	return resized
}

func LooksLikeSVG(data []byte) bool {
	trimmed := bytes.TrimSpace(data)
	if len(trimmed) > 1024 {
		trimmed = trimmed[:1024]
	}
	return strings.Contains(strings.ToLower(string(trimmed)), "<svg")
}

func DetectFileContentType(data []byte, fileName, headerContentType string) string {
	if LooksLikeSVG(data) {
		return "image/svg+xml"
	}

	headerContentType = strings.TrimSpace(strings.Split(headerContentType, ";")[0])
	if headerContentType != "" && headerContentType != "application/octet-stream" {
		return headerContentType
	}

	if ext := strings.ToLower(path.Ext(fileName)); ext != "" {
		if contentType := mime.TypeByExtension(ext); contentType != "" {
			return strings.Split(contentType, ";")[0]
		}
	}

	return http.DetectContentType(data)
}

func PrepareUploadFile(data []byte, fileName, folder, headerContentType string) ([]byte, string, string) {
	contentType := DetectFileContentType(data, fileName, headerContentType)

	if contentType == "image/svg+xml" {
		if strings.ToLower(path.Ext(fileName)) != ".svg" {
			fileName = strings.TrimSuffix(fileName, path.Ext(fileName)) + ".svg"
		}
		return data, fileName, contentType
	}

	if strings.HasPrefix(contentType, "image/") &&
		contentType != "image/gif" &&
		contentType != "image/svg+xml" &&
		contentType != "image/webp" {
		if optimized, err := OptimizeImageBytes(data, imageProfileForFolder(folder)); err == nil {
			if strings.ToLower(path.Ext(fileName)) != ".jpg" && strings.ToLower(path.Ext(fileName)) != ".jpeg" {
				fileName = strings.TrimSuffix(fileName, path.Ext(fileName)) + ".jpg"
			}
			return optimized, fileName, "image/jpeg"
		}
	}

	return data, fileName, contentType
}

func DecodeUploadSource(source string) ([]byte, string, error) {
	if strings.HasPrefix(source, "data:") {
		commaIndex := strings.Index(source, ",")
		if commaIndex == -1 {
			return nil, "", fmt.Errorf("invalid data URL")
		}

		metadata := source[:commaIndex]
		contentType := ""
		if semicolonIndex := strings.Index(metadata, ";"); semicolonIndex != -1 {
			contentType = strings.TrimPrefix(metadata[:semicolonIndex], "data:")
		}

		encoded := source[commaIndex+1:]
		if strings.Contains(metadata, ";base64") {
			decoded, err := base64.StdEncoding.DecodeString(encoded)
			if err != nil {
				return nil, "", fmt.Errorf("decode base64: %w", err)
			}
			return decoded, contentType, nil
		}
		decodedText, err := url.PathUnescape(encoded)
		if err != nil {
			return nil, "", fmt.Errorf("decode data URL: %w", err)
		}
		return []byte(decodedText), contentType, nil
	}

	if LooksLikeSVG([]byte(source)) {
		return []byte(source), "image/svg+xml", nil
	}

	rawBase64 := source
	if commaIndex := strings.Index(source, ","); commaIndex != -1 {
		rawBase64 = source[commaIndex+1:]
	}
	decoded, err := base64.StdEncoding.DecodeString(rawBase64)
	if err != nil {
		return nil, "", fmt.Errorf("decode base64: %w", err)
	}
	return decoded, "", nil
}
