CREATE EXTENSION IF NOT EXISTS "pgcrypto";

TRUNCATE TABLE cms_legal_documents;

-- =============================================================================
-- 1. TERMS AND CONDITIONS (EN & ID)
-- =============================================================================

INSERT INTO cms_legal_documents (id, doc_type, lang, title, description, sections_json)
VALUES
(
    gen_random_uuid(),
    'terms',
    'en',
    'Terms and Conditions',
    'These terms govern your use of Lapakita across Venture, Stall Owner, and Supplier roles. Please read them carefully before using the platform.',
    $json$[
      {
        "id": "platform-nature",
        "number": "1",
        "title": "Introduction & Platform Nature",
        "subsections": [
          {
            "body": "Lapakita is an online venue and operating platform connecting Ventures (business operators), Stall Owners, and B2B Suppliers. Lapakita is not a real estate broker, property manager, cleaner, law enforcement agent, or direct seller of physical products. Lapakita provides digital infrastructure, lease contract tools, escrow payment facilitation, POS operations, spend-only fund allocations, and smart operational alerts."
          }
        ]
      },
      {
        "id": "user-roles",
        "number": "2",
        "title": "User Roles & Multi-Persona Profiles",
        "subsections": [
          {
            "body": "A user registers a primary account verified by email and phone number. A single account may operate across three roles (Venture, Stall Owner, Supplier) with customizable role-specific display names and avatars. Within Venture operations, users may also assign staff accounts—including cashiers, front-specific stockers, and whole-business allocators—and remain responsible for all activities under their credentials."
          }
        ]
      },
      {
        "id": "identity-documents",
        "number": "3",
        "title": "Legal Identity Documents & Cross-Border Guidelines",
        "subsections": [
          {
            "title": "Supported Identity Documents",
            "body": "Users may upload valid identity documents for digital contract execution. For domestic transactions within the same country, official government National ID cards (such as Indonesian KTP for WNI) are accepted. For cross-border transactions or non-resident users, an active international Passport or KITAS/KITAP is required."
          },
          {
            "title": "Peer-to-Peer Document Review",
            "body": "Lapakita facilitates the encrypted display of watermarked identity documents for mutual inspection between Tenants and Stall Owners during leasing. Users are advised to verify their counterparty's identity details prior to executing any digital lease agreement."
          }
        ]
      },
      {
        "id": "stall-permanence-bazaar",
        "number": "4",
        "title": "Stall Classification & Short-Term Bazaar Events",
        "subsections": [
          {
            "title": "Operational Permanence Levels",
            "body": "Lapakita classifies properties into three distinct operational types: (a) Permanent (Independent properties with 24/7 access, physical sqm specifications, and no parent entity restrictions), (b) Semi-Permanent (Managed complex stalls such as mall shops, food court counters, and traditional market stalls bound by parent entity operating hours and parent complex names), and (c) Temporary (Short-term pop-up bazaar booths, street vendor spots, and food truck bays)."
          },
          {
            "title": "Pop-Up & Bazaar Event Booking & Lease Rules",
            "body": "Temporary bazaar booths are bound by specific event schedules, registration deadlines, and slot availability. Once rented, Ventures may choose which operating days of the event they wish to open. Any loss resulting from choosing not to operate on certain days rests with the Venture. If a Venture cancels after payment, the flat event fee is refunded, while the security deposit is forfeited and non-refundable to compensate the Owner for the lost booking opportunity."
          }
        ]
      },
      {
        "id": "leasing-contracts",
        "number": "5",
        "title": "Stall Leasing, Contracts & Payment Timelines",
        "subsections": [
          {
            "title": "Digital Lease Agreement & Owner Configurations",
            "body": "Stall Owners configure specific lease rules for their listings. For Permanent & Semi-Permanent stalls, rules include Start Date options (1st, 15th, End of Month, or custom dates between 1-28), Minimum Lease Months, and Payment Cycles (Monthly, Quarterly, Semesterly, Yearly). For Temporary stalls, rules include Minimum Lease Days, Start Day options (e.g. Event Day 1, Event Day 2, Event Week 1), and Daily/Monthly event pricing."
          },
          {
            "title": "Approval Lock & Payment Deadline",
            "body": "Upon Owner approval, the stall is temporarily locked and removed from public search. The Tenant must complete the initial rent and security deposit payment via the Payment Gateway on or before the selected Start Date."
          },
          {
            "title": "Ghosting Penalty & Contract Cancellation",
            "body": "If a Tenant fails to complete payment by the Start Date deadline, the Owner holds the right to cancel the contract. Instead of an automatic 1-star rating, the Tenant receives a 1-star reduction on their Tenant rating, and the failure date is recorded in the platform anti-spam tracker."
          },
          {
            "title": "Refundable Anti-Spam Commitment Fee",
            "body": "To protect Owners from application spam, Lapakita tracks each Tenant's failed payment count and last failure date. If a Tenant fails to pay twice (2x) within a rolling 30-day window, the account is flagged for 30 days and must submit a temporary 35% refundable commitment deposit when applying to rent a stall. If another failed payment occurs while already flagged, the flag period resets to 30 days from that latest failure date, so repeated failures keep the account flagged continuously. When the lease becomes active, 100% of the commitment deposit is applied toward the Tenant's initial rent and security deposit. If the application is rejected by the Owner or withdrawn before approval, the commitment deposit is refunded in full to the user's account."
          }
        ]
      },
      {
        "id": "escrow",
        "number": "6",
        "title": "Security Deposit & Escrow Handling",
        "subsections": [
          {
            "title": "Escrow Storage",
            "body": "Security deposits are collected via a licensed Payment Gateway Escrow and held neutrally during the lease term. Deposits do not reside in the Owner's personal bank account during active tenancy."
          },
          {
            "title": "Usage Scope",
            "body": "Security deposits exist strictly as a guarantee against physical property damage or lost key reproduction, not as daily punitive fines."
          },
          {
            "title": "Damage Claim & Appeal Process",
            "body": "Upon tenant exit, the Owner may submit a damage claim with itemized costs and timestamped photo evidence. The Tenant has a designated window to Accept or Appeal the claim. If Accepted, funds are disbursed to the Owner's registered payment method, and the remainder is returned to the Tenant's registered payment method. If Appealed, Lapakita Platform Support acts as a neutral administrative reviewer to inspect initial vs. final photo records and make a final binding deposit adjustment."
          },
          {
            "title": "Deposit Limits & Major Property Damage",
            "body": "The Security Deposit set by the Owner represents the maximum escrow guarantee recoverable directly through the platform. Lapakita is not liable for repair costs exceeding the deposited amount. In cases of severe property destruction or vandalism exceeding the deposit, Lapakita will disburse 100% of the available deposit to the Owner and provide verified identity document records to assist the Owner in formal legal proceedings. The offending user's account will be permanently blacklisted."
          }
        ]
      },
      {
        "id": "utilities-electricity",
        "number": "7",
        "title": "Utilities, Electricity & Operational Expenses",
        "subsections": [
          {
            "title": "Owner Provision",
            "body": "Stall Owners are responsible for providing basic operational utility infrastructure, including electrical power capacity (kVA), water meters, or plumbing connections as advertised in the listing."
          },
          {
            "title": "Tenant Usage & Billing Responsibility",
            "body": "Ongoing consumption of electricity, water, internet, trash disposal, or local market maintenance fees during the active lease term is the sole responsibility of the Tenant. Tenants must top up prepaid electricity tokens (PLN) or pay monthly utility bills directly."
          },
          {
            "title": "Utility Arrears Upon Exit",
            "body": "If a Tenant vacates a stall with unpaid post-paid utility bills or unpaid local maintenance fees, the Owner is entitled to deduct the exact outstanding arrears amount from the Tenant's escrow security deposit upon exit."
          }
        ]
      },
      {
        "id": "keys-access",
        "number": "8",
        "title": "Physical Keys, Duplication & Lock Cylinder Responsibility",
        "subsections": [
          {
            "title": "Initial Key Handover",
            "body": "Keys are handed over directly from the Owner to the Tenant at the start of the lease."
          },
          {
            "title": "Key Returns & Exit (Freedom of Return)",
            "body": "Returning physical keys upon lease termination is optional. Tenants are not penalized solely for unreturned keys, nor are they required to return duplicated sets."
          },
          {
            "title": "Key Duplication",
            "body": "Tenants are free to duplicate keys independently at local locksmiths at their own expense during the lease term."
          },
          {
            "title": "Owner Security Recommendation (Lock Cylinder Hygiene)",
            "body": "Lapakita strongly urges Stall Owners to replace the lock cylinder/knob set between different tenancies. If an Owner chooses to reuse an old lock set with spare keys, the Owner accepts all inherent security risks regarding potential duplicate keys. Lapakita bears no liability for property security breaches resulting from reused locks."
          },
          {
            "title": "Lost Key Protocol — Owner Has a Spare Key",
            "body": "If the Tenant loses their keys but the Owner has a master or spare key, the Tenant pays strictly for the key duplication fee, which can be deducted from the security deposit or paid directly to the Owner."
          },
          {
            "title": "Lost Key Protocol — Total Key Loss",
            "body": "If all keys are lost and a locksmith must pick the lock, forge a new key from scratch, or replace the entire lock cylinder: the Owner is responsible for managing the lock replacement process and covering any structural/lock cylinder hardware costs, as the underlying asset owner. The Tenant pays only for the cost of the individual key(s) created for them, as penalty for their negligence."
          }
        ]
      },
      {
        "id": "cleanliness-eviction",
        "number": "9",
        "title": "Stall Cleanliness, Abandoned Items & Evictions",
        "subsections": [
          {
            "title": "Cleanliness Duty",
            "body": "Tenants are fully responsible for removing all personal items and inventory upon exit. Owners are responsible for presenting a clean space to incoming tenants."
          },
          {
            "title": "Manual Listing Reactivation",
            "body": "Active or pending stalls are automatically hidden from the marketplace. Upon a tenant's exit or contract cancellation, the stall does NOT automatically reappear. It is the Owner's sole responsibility to manually reactivate/publish the listing once the physical space is clean and ready for new viewings."
          },
          {
            "title": "Abandoned Goods",
            "body": "Items left behind by an evicted or departed tenant after lease termination may be disposed of, kept, or cleared by the Stall Owner at their sole discretion. Lapakita bears no liability for abandoned property."
          }
        ]
      },
      {
        "id": "supplier-disputes",
        "number": "10",
        "title": "Supplier Marketplace & B2B Disputes",
        "subsections": [
          {
            "title": "Peer-to-Peer Transactions",
            "body": "The B2B Supplier Marketplace connects Ventures directly with Suppliers. Suppliers are responsible for keeping stock quantities, shelf-life dates, MOQ tiers, and custom loyalty or regular-buyer discount rules accurate."
          },
          {
            "title": "Dispute Handling",
            "body": "Lapakita does not provide manual admin arbitration for supplier product complaints (e.g. wrong ingredients, delayed deliveries, minor stock defects). Buyers and Suppliers must resolve issues via direct chat. Buyers retain full rights to leave public star ratings and reviews on product catalogs and supplier profiles."
          }
        ]
      },
      {
        "id": "payment-methods",
        "number": "11",
        "title": "Payment Methods & Disbursement Requirements",
        "subsections": [
          {
            "body": "Owners and Suppliers must register a valid bank account or e-wallet under Payment Methods for automated disbursements. Users must also register a valid payment method to receive potential security deposit refunds."
          }
        ]
      },
      {
        "id": "subscriptions-and-alerts",
        "number": "12",
        "title": "Prepaid Active Passes, Upgrades & Smart Alerts",
        "subsections": [
          {
            "title": "Prepaid Active Pass Model",
            "body": "Lapakita offers optional prepaid Single-Role and All-Access Ecosystem Bundle passes with no forced auto-debits. Core operations—including POS, unlimited staff accounts, multiple fronts, stall listings, preset rent ranges, and supplier catalogs—remain free with no artificial limits. Paid passes unlock smart alerts, profit range guardrails, stock/shelf-life recommendations, tenant approval analysis, buyer breakdowns, and on-demand summaries."
          },
          {
            "title": "No Double-Charging & Bundle Upgrade Deduction",
            "body": "Users cannot re-purchase a Single-Role pass that is already active. If a user with an active Single-Role pass upgrades to the All-Access Ecosystem Bundle, the value of the active role is automatically subtracted from the bundle price—whether on a monthly or annual pass."
          },
          {
            "title": "Pass Expiration",
            "body": "When a pass expires, the account reverts to the Free tier. No POS records, staff accounts, fund allocations, stall listings, catalog items, or historical contract data are deleted or locked."
          }
        ]
      }
    ]$json$::jsonb
),
(
    gen_random_uuid(),
    'terms',
    'id',
    'Syarat dan Ketentuan',
    'Ketentuan ini mengatur penggunaan Lapakita pada peran Venture, Pemilik Lapak, maupun Supplier. Harap baca dengan cermat sebelum menggunakan platform.',
    $json$[
      {
        "id": "platform-nature",
        "number": "1",
        "title": "Pengenalan & Sifat Platform",
        "subsections": [
          {
            "body": "Lapakita adalah platform operasional dan tempat daring yang menghubungkan Venture (pelaku usaha), Pemilik Lapak, dan Supplier B2B. Lapakita bukan perantara real estat, pengelola properti, petugas kebersihan, aparat penegak hukum, atau penjual langsung produk fisik. Lapakita menyediakan infrastruktur digital, alat kontrak sewa, fasilitasi pembayaran escrow, operasional POS, alokasi dana spend-only, dan peringatan operasional cerdas."
          }
        ]
      },
      {
        "id": "user-roles",
        "number": "2",
        "title": "Peran Pengguna & Profil Multi-Persona",
        "subsections": [
          {
            "body": "Pengguna mendaftarkan satu akun utama yang diverifikasi melalui email dan nomor telepon. Satu akun dapat beroperasi di tiga peran (Venture, Pemilik Lapak, Supplier) dengan nama tampilan dan avatar yang dapat disesuaikan per peran. Dalam operasional Venture, pengguna juga dapat menambahkan akun staf—seperti kasir, stocker per front, dan allocator lintas seluruh bisnis—dan tetap bertanggung jawab penuh atas seluruh aktivitas di bawah kredensial mereka."
          }
        ]
      },
      {
        "id": "identity-documents",
        "number": "3",
        "title": "Dokumen Identitas Legal & Panduan Lintas Negara",
        "subsections": [
          {
            "title": "Dokumen Identitas yang Didukung",
            "body": "Pengguna dapat mengunggah dokumen identitas resmi yang berlaku untuk pelaksanaan kontrak digital. Untuk transaksi domestik dalam negara yang sama, Kartu Identitas Nasional resmi (seperti KTP untuk WNI) dapat digunakan. Untuk transaksi sewa lintas negara atau pengguna non-residen, pengguna wajib melampirkan Paspor internasional aktif atau KITAS/KITAP."
          },
          {
            "title": "Pemeriksaan Dokumen Antar-Pihak",
            "body": "Lapakita memfasilitasi penayangan dokumen identitas ber-watermark untuk diperiksa secara transparan antara Penyewa dan Pemilik Lapak saat proses sewa. Pengguna disarankan untuk memeriksa detail identitas mitra sebelum menandatangani perjanjian sewa digital."
          }
        ]
      },
      {
        "id": "stall-permanence-bazaar",
        "number": "4",
        "title": "Klasifikasi Lapak & Acara Bazaar Jangka Pendek",
        "subsections": [
          {
            "title": "Tingkat Permanensi Operasional",
            "body": "Lapakita mengklasifikasikan properti menjadi tiga jenis operasional: (a) Permanen (Properti independen dengan akses 24/7, spesifikasi fisik m2, dan tanpa batasan entitas induk), (b) Semi-Permanen (Lapak dalam komplek terkelola seperti ruko mall, counter food court, dan pasar tradisional yang terikat jam operasional komplek induk), dan (c) Temporer (Booth bazaar pop-up jangka pendek, lapak pedagang kaki lima, dan area food truck)."
          },
          {
            "title": "Pemesanan & Aturan Sewa Event Bazaar Pop-Up",
            "body": "Booth bazaar temporer terikat oleh jadwal acara spesifik, batas waktu pendaftaran, dan ketersediaan slot. Setelah menyewa, Venture dapat memilih hari operasional yang diinginkan selama acara berlangsung. Risiko kerugian akibat memilih untuk tidak beroperasi pada hari tertentu menjadi tanggungan Venture. Jika Venture membatalkan setelah pembayaran, biaya event flat akan dikembalikan, sedangkan deposit jaminan hangus dan tidak dapat dikembalikan sebagai kompensasi atas hilangnya peluang sewa bagi Pemilik."
          }
        ]
      },
      {
        "id": "leasing-contracts",
        "number": "5",
        "title": "Penyewaan Lapak, Kontrak & Batas Waktu Pembayaran",
        "subsections": [
          {
            "title": "Perjanjian Sewa Digital & Konfigurasi Pemilik",
            "body": "Pemilik Lapak mengonfigurasi aturan sewa khusus untuk listing mereka. Untuk lapak Permanen & Semi-Permanen, aturan mencakup opsi Tanggal Mulai (Tanggal 1, 15, Akhir Bulan, atau tanggal kustom 1-28), Minimal Bulan Sewa, dan Siklus Pembayaran (Bulanan, Tiga Bulanan, Semesteran, Tahunan). Untuk lapak Temporer, aturan mencakup Minimal Hari Sewa, opsi Hari Mulai (misal: Hari Ke-1 Event, Minggu Ke-1 Event), dan harga harian/bulanan event."
          },
          {
            "title": "Penguncian Persetujuan & Batas Waktu Pembayaran",
            "body": "Setelah disetujui Pemilik, lapak dikunci sementara dan dihapus dari pencarian publik. Penyewa harus menyelesaikan pembayaran sewa awal dan deposit jaminan melalui Payment Gateway pada atau sebelum Tanggal Mulai yang dipilih."
          },
          {
            "title": "Sanksi Ghosting & Pembatalan Kontrak",
            "body": "Jika Tenant gagal menyelesaikan pembayaran sesuai batas waktu Tanggal Mulai, Pemilik berhak membatalkan kontrak. Alih-alih otomatis memberikan rating 1 bintang, rating Tenant akan dikurangi 1 bintang dan tanggal kegagalan bayar dicatat pada pelacak anti-spam platform."
          },
          {
            "title": "Biaya Komitmen Anti-Spam (Dapat Dikembalikan)",
            "body": "Untuk melindungi Pemilik dari spam pengajuan, Lapakita melacak jumlah kegagalan bayar dan tanggal gagal bayar terakhir setiap Tenant. Jika Tenant gagal membayar dua (2) kali dalam rentang 30 hari berjalan, akun akan ditandai (flagged) selama 30 hari dan wajib menyerahkan deposit komitmen sementara sebesar 35% yang dapat dikembalikan saat mengajukan sewa lapak. Jika terjadi kegagalan bayar lagi saat masih berstatus flagged, masa flag di-reset menjadi 30 hari sejak tanggal gagal bayar terbaru, sehingga kegagalan berulang membuat akun tetap flagged. Saat sewa aktif, 100% deposit komitmen dialokasikan ke sewa awal dan deposit jaminan Tenant. Jika pengajuan ditolak oleh Pemilik atau ditarik sebelum disetujui, deposit komitmen dikembalikan penuh ke akun pengguna."
          }
        ]
      },
      {
        "id": "escrow",
        "number": "6",
        "title": "Deposit Jaminan & Penanganan Escrow",
        "subsections": [
          {
            "title": "Penyimpanan Escrow",
            "body": "Deposit jaminan dikumpulkan melalui Escrow Payment Gateway berlisensi dan disimpan secara netral selama masa sewa. Deposit tidak masuk ke rekening pribadi Pemilik selama masa sewa aktif."
          },
          {
            "title": "Cakupan Penggunaan",
            "body": "Deposit jaminan berlaku murni sebagai jaminan atas kerusakan fisik properti atau penggantian kunci yang hilang, bukan sebagai denda harian."
          },
          {
            "title": "Klaim Kerusakan & Proses Banding",
            "body": "Saat Penyewa keluar, Pemilik dapat mengajukan klaim kerusakan beserta rincian biaya dan bukti foto berstempel waktu. Penyewa memiliki tenggat waktu untuk Menerima atau Mengajukan Banding. Jika Diterima, dana dicairkan ke metode pembayaran Pemilik dan sisanya dikembalikan ke metode pembayaran Penyewa. Jika Dibanding, Dukungan Platform Lapakita bertindak sebagai peninjau netral untuk memeriksa bukti foto awal vs akhir dan menetapkan penyesuaian deposit final yang mengikat."
          },
          {
            "title": "Batas Deposit & Kerusakan Properti Mayor",
            "body": "Deposit Jaminan yang ditetapkan Pemilik merupakan batas jaminan escrow maksimum yang dapat dipulihkan langsung melalui platform. Lapakita tidak bertanggung jawab atas biaya perbaikan yang melebihi jumlah deposit. Dalam kasus perusakan properti secara berat yang melebihi deposit, Lapakita akan mencairkan 100% deposit yang tersedia kepada Pemilik dan menyerahkan bukti dokumen identitas terverifikasi untuk membantu Pemilik dalam proses hukum formal. Akun pengguna yang melanggar akan di-blacklist permanen."
          }
        ]
      },
      {
        "id": "utilities-electricity",
        "number": "7",
        "title": "Utilitas, Listrik & Biaya Operasional",
        "subsections": [
          {
            "title": "Penyediaan oleh Pemilik",
            "body": "Pemilik Lapak bertanggung jawab menyediakan infrastruktur dasar utilitas operasional, termasuk kapasitas daya listrik (kVA), meteran air, atau sambungan pipa sesuai iklan listing."
          },
          {
            "title": "Penggunaan & Tagihan Penyewa",
            "body": "Konsumsi listrik, air, internet, kebersihan, atau iuran pemeliharaan lingkungan selama masa sewa aktif menjadi tanggung jawab penuh Penyewa. Penyewa wajib mengisi ulang token listrik prabayar (PLN) atau membayar tagihan utilitas pascabayar secara langsung."
          },
          {
            "title": "Tunggakan Utilitas Saat Keluar",
            "body": "Jika Penyewa keluar dengan meninggalkan tunggakan tagihan utilitas atau iuran lingkungan yang belum dibayar, Pemilik berhak memotong nominal tunggakan tersebut dari deposit jaminan escrow Penyewa saat keluar."
          }
        ]
      },
      {
        "id": "keys-access",
        "number": "8",
        "title": "Kunci Fisik, Duplikasi & Tanggung Jawab Silinder Kunci",
        "subsections": [
          {
            "title": "Serah Terima Kunci Awal",
            "body": "Kunci diserahterimakan langsung dari Pemilik kepada Penyewa pada awal masa sewa."
          },
          {
            "title": "Pengembalian Kunci & Keluar (Kebebasan Pengembalian)",
            "body": "Pengembalian kunci fisik saat pengakhiran sewa bersifat opsional. Penyewa tidak dikenakan denda hanya karena kunci tidak dikembalikan, dan tidak diwajibkan mengembalikan kunci hasil duplikasi."
          },
          {
            "title": "Duplikasi Kunci",
            "body": "Penyewa bebas menduplikasi kunci secara mandiri di tukang kunci lokal atas biaya sendiri selama masa sewa."
          },
          {
            "title": "Rekomendasi Keamanan Pemilik (Higiene Silinder Kunci)",
            "body": "Lapakita sangat menyarankan Pemilik Lapak untuk mengganti set silinder/knob kunci di antara penyewa yang berbeda. Jika Pemilik memilih untuk menggunakan kembali set kunci lama, Pemilik menanggung seluruh risiko keamanan terkait potensi kunci duplikat. Lapakita tidak bertanggung jawab atas pelanggaran keamanan properti akibat penggunaan kunci lama."
          },
          {
            "title": "Protokol Kunci Hilang — Pemilik Memiliki Kunci Cadangan",
            "body": "Jika Penyewa menghilangkan kunci namun Pemilik memiliki kunci utama/cadangan, Penyewa murni hanya membayar biaya duplikasi kunci, yang dapat dipotong dari deposit jaminan atau dibayarkan langsung ke Pemilik."
          },
          {
            "title": "Protokol Kunci Hilang — Kehilangan Kunci Total",
            "body": "Jika seluruh kunci hilang dan tukang kunci harus membongkar, membuat kunci baru dari nol, atau mengganti seluruh silinder kunci: Pemilik bertanggung jawab mengelola proses penggantian dan menanggung biaya perangkat keras silinder kunci sebagai pemilik aset. Penyewa hanya membayar biaya pembuatan kunci individu untuk mereka sebagai sanksi atas kelalaian."
          }
        ]
      },
      {
        "id": "cleanliness-eviction",
        "number": "9",
        "title": "Kebersihan Lapak, Barang Tertinggal & Pengosongan",
        "subsections": [
          {
            "title": "Tanggung Jawab Kebersihan",
            "body": "Penyewa bertanggung jawab penuh untuk mengosongkan seluruh barang pribadi dan inventaris saat keluar. Pemilik bertanggung jawab menyajikan ruang yang bersih kepada penyewa baru."
          },
          {
            "title": "Reaktivasi Listing Manual",
            "body": "Lapak yang sedang aktif atau pending secara otomatis tersembunyi dari marketplace. Saat penyewa keluar atau kontrak dibatalkan, lapak TIDAK otomatis muncul kembali. Pemilik bertanggung jawab penuh untuk mereaktivasi/mempublikasikan kembali listing secara manual setelah ruang fisik bersih dan siap dipublikasikan."
          },
          {
            "title": "Barang Tertinggal",
            "body": "Barang yang ditinggalkan oleh penyewa yang keluar setelah pengakhiran sewa dapat dibuang, disimpan, atau dibersihkan oleh Pemilik Lapak atas diskresi penuh mereka. Lapakita tidak bertanggung jawab atas barang yang ditinggalkan."
          }
        ]
      },
      {
        "id": "supplier-disputes",
        "number": "10",
        "title": "Marketplace Supplier & Sengketa B2B",
        "subsections": [
          {
            "title": "Transaksi Peer-to-Peer",
            "body": "Marketplace Supplier B2B menghubungkan Venture secara langsung dengan Supplier. Supplier bertanggung jawab menjaga keakuratan jumlah stok, tanggal umur simpan (shelf life), tingkatan MOQ, serta aturan diskon loyalitas atau pembeli tetap."
          },
          {
            "title": "Penanganan Sengketa",
            "body": "Lapakita tidak menyediakan arbitrase admin manual untuk keluhan produk supplier (misal: salah bahan, keterlambatan pengiriman, cacat stok ringan). Pembeli dan Supplier harus menyelesaikan masalah melalui chat langsung. Pembeli tetap berhak memberikan ulasan dan rating bintang publik pada katalog produk dan profil supplier."
          }
        ]
      },
      {
        "id": "payment-methods",
        "number": "11",
        "title": "Metode Pembayaran & Persyaratan Pencairan Dana",
        "subsections": [
          {
            "body": "Pemilik dan Supplier wajib mendaftarkan rekening bank atau e-wallet yang valid pada menu Metode Pembayaran untuk pencairan dana otomatis. Pengguna juga wajib mendaftarkan metode pembayaran yang valid untuk menerima potensi pengembalian deposit."
          }
        ]
      },
      {
        "id": "subscriptions-and-alerts",
        "number": "12",
        "title": "Active Pass Prabayar, Upgrade & Peringatan Cerdas",
        "subsections": [
          {
            "title": "Model Active Pass Prabayar",
            "body": "Lapakita menawarkan pass opsional prabayar Single-Role dan All-Access Ecosystem Bundle tanpa auto-debit paksa. Operasional inti—termasuk POS, akun staf tanpa batas, banyak front, listing lapak, preset rentang harga sewa, dan katalog supplier—tetap gratis tanpa batasan buatan. Pass berbayar membuka peringatan cerdas, pagar batas profit, rekomendasi stok/umur simpan, analisis persetujuan penyewa, rincian pembeli, dan ringkasan bisnis on-demand."
          },
          {
            "title": "Tanpa Tagihan Ganda & Potongan Harga Upgrade Bundle",
            "body": "Pengguna tidak dapat membeli ulang pass Single-Role yang masih aktif. Jika pengguna dengan pass Single-Role aktif melakukan upgrade ke All-Access Ecosystem Bundle, nilai dari role yang sudah aktif akan dikurangi secara otomatis dari harga bundle—baik untuk pass bulanan maupun tahunan."
          },
          {
            "title": "Berakhirnya Masa Aktif Pass",
            "body": "Saat masa aktif pass berakhir, akun akan kembali ke tier Gratis. Tidak ada data POS, akun staf, alokasi dana, listing lapak, item katalog, maupun riwayat kontrak yang dihapus atau dikunci."
          }
        ]
      }
    ]$json$::jsonb
)
ON CONFLICT (doc_type, lang) DO UPDATE
SET title = EXCLUDED.title, description = EXCLUDED.description, sections_json = EXCLUDED.sections_json, updated_at = CURRENT_TIMESTAMP;

-- =============================================================================
-- 2. PRIVACY POLICY (EN & ID)
-- =============================================================================

INSERT INTO cms_legal_documents (id, doc_type, lang, title, description, sections_json)
VALUES
(
    gen_random_uuid(),
    'privacy',
    'en',
    'Privacy Policy',
    'This policy explains what data Lapakita collects, how it is used, and the protections in place across Venture, Owner, and Supplier roles.',
    $json$[
      {
        "id": "data-collected",
        "number": "1",
        "title": "Data We Collect",
        "subsections": [
          {
            "title": "Account Identity & Role Profiles",
            "body": "Full name, email address, multi-phone contact numbers (WhatsApp), role-specific avatars, display names, and encrypted password credentials."
          },
          {
            "title": "Verification & Identity Documents",
            "body": "ID card (KTP) photo, Passport photo, document numbers, and official business document photos collected prior to lease signing, stall publishing, or supplier activation."
          },
          {
            "title": "Payment & Disbursement Data",
            "body": "Bank account or e-wallet holder name, provider code, and account number stored under Payment Methods for automated payment routing and escrow refunds/disbursements."
          },
          {
            "title": "Operational & Allocation Data",
            "body": "POS sales entries, stock levels, shelf-life batch dates, stock transfers, spend-only fund allocations, item prices, profit range thresholds, rental payment history, chat messages, and uploaded property media."
          }
        ]
      },
      {
        "id": "data-usage",
        "number": "2",
        "title": "How We Use Your Data",
        "subsections": [
          {
            "body": "To facilitate digital lease contracts, short-term bazaar booth bookings, billing, and automated transfers."
          },
          {
            "body": "To display B2B supplier catalogs to relevant venture business categories and power privacy-safe aggregated stock opportunity insights."
          },
          {
            "body": "To generate on-demand business summaries, smart operational alerts, and shelf-life or pricing guardrails strictly for your own account."
          },
          {
            "body": "To allow peer-to-peer identity inspection between Tenants and Owners during digital contract execution or deposit appeals."
          }
        ]
      },
      {
        "id": "data-protection",
        "number": "3",
        "title": "Data Protection & Non-Disclosure",
        "subsections": [
          {
            "title": "No Data Selling",
            "body": "Lapakita strictly never sells, rents, or trades user personal data, business revenues, or private transaction logs to third-party advertisers or data brokers."
          },
          {
            "title": "Privacy of Revenue Data",
            "body": "Individual venture revenue figures and POS ledgers are strictly private to the user's business account. Stall Owners cannot view a tenant's exact gross revenue or profit margins, and Suppliers cannot view individual identities of non-regular buyers."
          },
          {
            "title": "Secure Infrastructure",
            "body": "All sensitive payload data, API tokens, and credentials are encrypted using industry-standard protocols (TLS/SSL) and stored securely."
          }
        ]
      },
      {
        "id": "data-retention",
        "number": "4",
        "title": "Data Retention & User Rights",
        "subsections": [
          {
            "body": "Users may request account deactivation and data erasure, provided there are no active binding lease contracts, pending escrow deposit claims, unfulfilled B2B orders, or active event bookings associated with the account."
          }
        ]
      }
    ]$json$::jsonb
),
(
    gen_random_uuid(),
    'privacy',
    'id',
    'Kebijakan Privasi',
    'Kebijakan ini menjelaskan data apa yang dikumpulkan Lapakita, bagaimana data digunakan, dan perlindungan yang diterapkan pada peran Venture, Pemilik, dan Supplier.',
    $json$[
      {
        "id": "data-collected",
        "number": "1",
        "title": "Data yang Kami Kumpulkan",
        "subsections": [
          {
            "title": "Identitas Akun & Profil Peran",
            "body": "Nama lengkap, alamat email, nomor telepon kontak (WhatsApp), avatar per peran, nama tampilan, dan kredensial kata sandi terenkripsi."
          },
          {
            "title": "Dokumen Identitas Legal",
            "body": "Foto KTP, foto Paspor, nomor identitas resmi, dan foto dokumen bisnis yang diunggah sebelum penandatanganan sewa, publikasi lapak, atau aktivasi supplier."
          },
          {
            "title": "Data Pembayaran & Pencairan",
            "body": "Nama pemilik rekening bank atau e-wallet, kode penyedia, dan nomor rekening yang disimpan pada Metode Pembayaran untuk perutean pembayaran otomatis dan pengembalian/pencairan escrow."
          },
          {
            "title": "Data Operasional & Alokasi",
            "body": "Entri penjualan POS, tingkat stok, tanggal batch umur simpan, transfer stok antar front, alokasi dana spend-only, harga barang, batas rentang profit, riwayat pembayaran sewa, pesan chat, dan media properti yang diunggah."
          }
        ]
      },
      {
        "id": "data-usage",
        "number": "2",
        "title": "Bagaimana Kami Menggunakan Data Anda",
        "subsections": [
          {
            "body": "Untuk memfasilitasi kontrak sewa digital, pemesanan booth bazaar temporer, penagihan, dan transfer otomatis."
          },
          {
            "body": "Untuk menampilkan katalog supplier B2B ke kategori bisnis Venture yang relevan serta menghasilkan insight peluang stok teragregasi yang aman privasinya."
          },
          {
            "body": "Untuk menghasilkan ringkasan bisnis on-demand, peringatan operasional cerdas, serta pagar batas harga dan umur simpan khusus bagi akun Anda sendiri."
          },
          {
            "body": "Untuk memungkinkan pemeriksaan identitas antar-pihak (Penyewa dan Pemilik Lapak) saat pelaksanaan kontrak digital atau sengketa deposit."
          }
        ]
      },
      {
        "id": "data-protection",
        "number": "3",
        "title": "Perlindungan Data & Kerahasiaan",
        "subsections": [
          {
            "title": "Tidak Ada Penjualan Data",
            "body": "Lapakita secara ketat tidak pernah menjual, menyewakan, atau memperdagangkan data pribadi pengguna, pendapatan bisnis, atau log transaksi pribadi ke pengiklan pihak ketiga atau broker data."
          },
          {
            "title": "Kerahasiaan Data Pendapatan",
            "body": "Angka pendapatan individu Venture dan pembukuan POS bersifat pribadi khusus untuk akun bisnis pengguna. Pemilik Lapak tidak dapat melihat pendapatan kotor atau margin keuntungan penyewa secara tepat, dan Supplier tidak dapat melihat identitas personal dari pembeli non-regular."
          },
          {
            "title": "Infrastruktur Aman",
            "body": "Seluruh data payload sensitif, token API, dan kredensial dienkripsi menggunakan protokol standar industri (TLS/SSL) dan disimpan secara aman."
          }
        ]
      },
      {
        "id": "data-retention",
        "number": "4",
        "title": "Retensi Data & Hak Pengguna",
        "subsections": [
          {
            "body": "Pengguna dapat mengajukan penonaktifan akun dan penghapusan data, selama tidak ada kontrak sewa aktif yang mengikat, klaim deposit escrow yang tertunda, pesanan B2B yang belum dipenuhi, atau pemesanan event aktif yang terkait dengan akun tersebut."
          }
        ]
      }
    ]$json$::jsonb
)
ON CONFLICT (doc_type, lang) DO UPDATE
SET title = EXCLUDED.title, description = EXCLUDED.description, sections_json = EXCLUDED.sections_json, updated_at = CURRENT_TIMESTAMP;

-- =============================================================================
-- 3. COOKIES & LOCAL STORAGE POLICY (EN & ID)
-- =============================================================================

INSERT INTO cms_legal_documents (id, doc_type, lang, title, description, sections_json)
VALUES
(
    gen_random_uuid(),
    'cookies',
    'en',
    'Cookies & Local Storage Policy',
    'Lapakita uses minimal browser storage — strictly for essential functionality, never for invasive tracking or ad retargeting.',
    $json$[
      {
        "id": "what-we-store",
        "number": "1",
        "title": "What We Store",
        "subsections": [
          {
            "title": "Session State",
            "body": "Keeping you logged in securely across page reloads."
          },
          {
            "title": "Active Role & Profile Preference",
            "body": "Remembering whether you last operated in Venture, Owner, or Supplier mode."
          },
          {
            "title": "POS Cache",
            "body": "Temporarily caching POS cart items and product lists locally so your cashier interface remains fast and responsive even during minor network drops."
          }
        ]
      },
      {
        "id": "third-party-cookies",
        "number": "2",
        "title": "Third-Party Cookies",
        "subsections": [
          {
            "body": "We do not use invasive third-party tracking cookies, cross-site behavioral tracking scripts, or ad-retargeting pixels. Third-party scripts are strictly limited to secure Payment Gateway iFrames (Midtrans/Xendit) for payment processing."
          }
        ]
      }
    ]$json$::jsonb
),
(
    gen_random_uuid(),
    'cookies',
    'id',
    'Kebijakan Cookie & Penyimpanan Lokal',
    'Lapakita menggunakan penyimpanan browser minimal — murni untuk fungsionalitas esensial, tidak pernah untuk pelacakan invasif atau penargetan ulang iklan.',
    $json$[
      {
        "id": "what-we-store",
        "number": "1",
        "title": "Apa yang Kami Simpan",
        "subsections": [
          {
            "title": "Status Sesi",
            "body": "Menjaga Anda tetap masuk secara aman saat memuat ulang halaman."
          },
          {
            "title": "Peran Aktif & Preferensi Profil",
            "body": "Mengingat apakah Anda terakhir beroperasi dalam mode Venture, Pemilik, atau Supplier."
          },
          {
            "title": "Tembolok (Cache) POS",
            "body": "Menyimpan sementara item keranjang POS dan daftar produk secara lokal agar antarmuka kasir Anda tetap cepat dan responsif bahkan saat ada kendala jaringan ringan."
          }
        ]
      },
      {
        "id": "third-party-cookies",
        "number": "2",
        "title": "Cookie Pihak Ketiga",
        "subsections": [
          {
            "body": "Kami tidak menggunakan cookie pelacak pihak ketiga yang invasif, skrip pelacak perilaku lintas situs, atau piksel penargetan ulang iklan. Skrip pihak ketiga dibatasi secara ketat hanya untuk iFrame Payment Gateway aman (Midtrans/Xendit) untuk pemrosesan pembayaran."
          }
        ]
      }
    ]$json$::jsonb
)
ON CONFLICT (doc_type, lang) DO UPDATE
SET title = EXCLUDED.title, description = EXCLUDED.description, sections_json = EXCLUDED.sections_json, updated_at = CURRENT_TIMESTAMP;