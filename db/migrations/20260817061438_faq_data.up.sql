CREATE EXTENSION IF NOT EXISTS "pgcrypto";

TRUNCATE TABLE cms_public_faqs;

-- =============================================================================
-- 1. GENERAL & PLATFORM (role_type: 'all')
-- =============================================================================
-- English (en)
INSERT INTO
    cms_public_faqs (
        id,
        lang,
        sub_topic_title,
        question,
        answer,
        role_type,
        sort_order
    )
VALUES
    (
        gen_random_uuid (),
        'en',
        'Platform Fundamentals',
        'What is Lapakita?',
        'Lapakita is an all-in-one digital operating platform designed specifically for SMEs (UMKM). It unifies physical stall rentals (permanent, semi-permanent, and temporary bazaar spaces), built-in POS with multi-front management, smart operational alerts, and a B2B supplier marketplace into a single ecosystem.',
        'all',
        1
    ),
    (
        gen_random_uuid (),
        'en',
        'Platform Fundamentals',
        'How does the single account multi-role system work?',
        'You only need one email and phone number to register. From your profile menu, you can toggle between Venture, Stall Owner, and Supplier modes. Each role has its own isolated dashboard, settings, and workflows, eliminating the need for multiple accounts.',
        'all',
        2
    ),
    (
        gen_random_uuid (),
        'en',
        'Platform Fundamentals',
        'Is Lapakita a mobile app or web platform?',
        'Lapakita is built as a responsive web application optimized for smartphones, tablets, and desktop computers. Cashiers can easily process transactions on mobile phones while property owners manage portfolios on desktops.',
        'all',
        3
    ),
    (
        gen_random_uuid (),
        'en',
        'Pricing, Plans & Subscriptions',
        'Is Lapakita free to use?',
        'Yes! Core operations — including POS, unlimited staff accounts, multiple fronts, spend-only fund allocations, stall listings, preset rent ranges, and supplier catalogs — are completely free with no artificial caps.',
        'all',
        4
    ),
    (
        gen_random_uuid (),
        'en',
        'Pricing, Plans & Subscriptions',
        'What is the difference between Single-Role and All-Access Plans?',
        'Our Single-Role Plan is Rp 19,000/month (or Rp 171,000/year) and unlocks smart alerts and analysis tools for one role. The All-Access Ecosystem Bundle is Rp 45,000/month (or Rp 405,000/year) and unlocks premium features across all three roles simultaneously.',
        'all',
        5
    ),
    (
        gen_random_uuid (),
        'en',
        'Pricing, Plans & Subscriptions',
        'What if I already have an active Single-Role pass and want to buy the All-Access Bundle?',
        'You will never be charged twice for a role you already own. You cannot re-purchase a Single-Role pass that is still active, and when you upgrade to the All-Access Bundle while a Single-Role pass is running, the value of your active role is automatically subtracted from the bundle price — whether on a monthly or annual pass.',
        'all',
        6
    ),
    (
        gen_random_uuid (),
        'en',
        'Account Security & Verification',
        'Do I need to upload an ID card (KTP) during registration?',
        'No. Registration requires only your name, email, phone number, and password. ID verification (KYC) is requested gradually — only when you are ready to sign a binding lease contract, list a stall, or register as a supplier.',
        'all',
        7
    ),
    (
        gen_random_uuid (),
        'en',
        'Account Security & Verification',
        'Is my business revenue data kept private?',
        'We enforce strict data privacy. Your POS sales ledgers and financial profits are strictly confidential to your business account. Stall owners cannot view your net revenue, and suppliers cannot view the personal identities of non-regular buyers.',
        'all',
        8
    );

-- Indonesian (id)
INSERT INTO
    cms_public_faqs (
        id,
        lang,
        sub_topic_title,
        question,
        answer,
        role_type,
        sort_order
    )
VALUES
    (
        gen_random_uuid (),
        'id',
        'Dasar Platform',
        'Apa itu Lapakita?',
        'Lapakita adalah platform operasional digital serba ada yang dirancang khusus untuk UMKM. Platform ini menyatukan penyewaan lapak fisik (permanen, semi-permanen, dan bazaar temporer), sistem Kasir POS dengan manajemen multi-front, peringatan operasional cerdas, dan marketplace supplier B2B ke dalam satu ekosistem terpadu.',
        'all',
        1
    ),
    (
        gen_random_uuid (),
        'id',
        'Dasar Platform',
        'Bagaimana cara kerja sistem satu akun multi-peran?',
        'Anda hanya membutuhkan satu email dan nomor telepon untuk mendaftar. Dari menu profil, Anda dapat beralih antara mode Venture, Pemilik Lapak, dan Supplier. Setiap peran memiliki dashboard, pengaturan, dan alur kerja mandiri, tanpa perlu membuat banyak akun.',
        'all',
        2
    ),
    (
        gen_random_uuid (),
        'id',
        'Dasar Platform',
        'Apakah Lapakita berupa aplikasi mobile atau platform web?',
        'Lapakita dibangun sebagai aplikasi web responsif yang dioptimalkan untuk ponsel pintar, tablet, dan komputer desktop. Kasir dapat dengan mudah memproses transaksi melalui ponsel, sementara pemilik properti mengelola portofolio di desktop.',
        'all',
        3
    ),
    (
        gen_random_uuid (),
        'id',
        'Harga, Paket & Berlangganan',
        'Apakah Lapakita gratis digunakan?',
        'Ya! Operasional inti — termasuk POS, akun staf tanpa batas, banyak front, alokasi dana spend-only, listing lapak, preset rentang harga sewa, dan katalog supplier — sepenuhnya gratis tanpa batasan buatan.',
        'all',
        4
    ),
    (
        gen_random_uuid (),
        'id',
        'Harga, Paket & Berlangganan',
        'Apa perbedaan antara Paket Single-Role dan All-Access?',
        'Paket Single-Role seharga Rp 19.000/bulan (atau Rp 171.000/tahun) membuka peringatan cerdas dan alat analisis untuk satu peran saja. Paket All-Access Bundle seharga Rp 45.000/bulan (atau Rp 405.000/tahun) membuka seluruh fitur premium di ketiga peran sekaligus secara bersamaan.',
        'all',
        5
    ),
    (
        gen_random_uuid (),
        'id',
        'Harga, Paket & Berlangganan',
        'Bagaimana jika saya sudah punya pass Single-Role aktif dan ingin membeli All-Access Bundle?',
        'Anda tidak akan pernah ditagih dua kali untuk role yang sudah aktif. Anda tidak bisa membeli ulang pass Single-Role yang masih berjalan, dan saat upgrade ke All-Access Bundle, nilai role yang sudah aktif akan dikurangi secara otomatis dari harga bundle — baik untuk paket bulanan maupun tahunan.',
        'all',
        6
    ),
    (
        gen_random_uuid (),
        'id',
        'Keamanan Akun & Verifikasi',
        'Apakah saya wajib mengunggah KTP saat pendaftaran?',
        'Tidak. Pendaftaran hanya membutuhkan nama, email, nomor telepon, dan kata sandi. Verifikasi identitas (KYC) diminta secara bertahap — hanya saat Anda siap menandatangani kontrak sewa, memublikasikan lapak, atau mendaftar sebagai supplier.',
        'all',
        7
    ),
    (
        gen_random_uuid (),
        'id',
        'Keamanan Akun & Verifikasi',
        'Apakah data pendapatan bisnis saya dijaga kerahasiaannya?',
        'Kami menerapkan privasi data yang ketat. Pembukuan penjualan POS dan keuntungan finansial Anda bersifat rahasia untuk akun bisnis Anda. Pemilik lapak tidak dapat melihat pendapatan bersih Anda, dan supplier tidak dapat melihat identitas pribadi pembeli non-regular.',
        'all',
        8
    );

-- =============================================================================
-- 2. VENTURE & BUSINESS OPERATIONS (role_type: 'venture')
-- =============================================================================
-- English (en)
INSERT INTO
    cms_public_faqs (
        id,
        lang,
        sub_topic_title,
        question,
        answer,
        role_type,
        sort_order
    )
VALUES
    (
        gen_random_uuid (),
        'en',
        'POS, Multi-Front & Staff Operations',
        'Can I use Lapakita if I don''t rent a physical stall from the platform?',
        'Yes! Home-based businesses, cloud kitchens, online stores, or businesses renting spaces elsewhere can fully use our POS cashier, unlimited staff accounts, spend-only fund allocations, inventory tracking, and supplier marketplace.',
        'venture',
        1
    ),
    (
        gen_random_uuid (),
        'en',
        'POS, Multi-Front & Staff Operations',
        'How do staff roles, front stockers, and allocators work?',
        'You can create unlimited staff accounts with custom permissions. Front-specific stockers manage purchases and stock strictly for their assigned front(s), while an Allocator has whole-business access to assign enabled stocks/products, transfer stock between fronts (even to fix accidental purchases), and manage spend-only fund allocations.',
        'venture',
        2
    ),
    (
        gen_random_uuid (),
        'en',
        'POS, Multi-Front & Staff Operations',
        'How do spend-only fund allocations and allocation alerts work?',
        'You can allocate spend-only budgets down to each front or at the whole-business level. When a front''s allocation balance runs low in the supplier marketplace, staff can submit a top-up request that goes directly to your Allocation Alerts list for review.',
        'venture',
        3
    ),
    (
        gen_random_uuid (),
        'en',
        'Stall Search, Permanence & Preset Pricing',
        'How do the Operational Permanence Search Tabs work?',
        'You can filter spaces by 3 operational levels: Permanent (standalone shophouses with 24/7 access & sqm physical specs), Semi-Permanent (mall shops, food courts, and traditional market stalls bound by parent complex operating hours), and Temporary (short-term bazaar booths, food truck spots, and street vendor spots).',
        'venture',
        4
    ),
    (
        gen_random_uuid (),
        'en',
        'Stall Search, Permanence & Preset Pricing',
        'How does the Landmark & Radius search work?',
        'You can search by city or street, or pair a specific landmark (such as a university, school, or office complex) with a custom radius distance (e.g., within 3 km) to find nearby available stalls.',
        'venture',
        5
    ),
    (
        gen_random_uuid (),
        'en',
        'Stall Search, Permanence & Preset Pricing',
        'How does the Preset Rent & Deposit filter work?',
        'Simply choose your Business Type and permanence level (Permanent, Semi-Permanent, or Temporary). Based on our valuation presets, Lapakita displays realistic Min–Max rent and security deposit ranges tailored to your business type — no need to guess capital or calculate break-even timelines manually.',
        'venture',
        6
    ),
    (
        gen_random_uuid (),
        'en',
        'Lease Contracts, Keys & Deposits',
        'What happens once the owner approves my lease request?',
        'A digital contract is created with price-locked terms. Once you complete the initial rent payment and security deposit through the Payment Gateway on or before your selected start date, the lease becomes active. Failing to pay by the deadline allows the Owner to cancel the booking, deduct 1 star from your Tenant rating, and record a failed payment toward anti-spam flagging.',
        'venture',
        7
    ),
    (
        gen_random_uuid (),
        'en',
        'Lease Contracts, Keys & Deposits',
        'Where does my security deposit go?',
        'Your deposit is stored safely in a neutral Escrow Payment Gateway account — not in the owner''s personal bank account. It is fully refunded to your registered payment method upon lease completion, provided there are no unreturned key fees or physical property damages.',
        'venture',
        8
    ),
    (
        gen_random_uuid (),
        'en',
        'Smart Alerts & Profit Guardrails',
        'What are Profit Range Guardrail Alerts and discount recommendations?',
        'You can define a minimum and maximum profit target per item (as a percentage of cost or a flat Rp amount). With a Premium pass, Lapakita alerts you when sales velocity suggests adjusting price within your profit range, and recommends flat or percentage discounts when stock is approaching its shelf-life limit.',
        'venture',
        9
    ),
    (
        gen_random_uuid (),
        'en',
        'Smart Alerts & Profit Guardrails',
        'What does the Business Analysis Summarizer do?',
        'It compiles an on-demand summary of your fronts, top/slow items, stock health, and pricing alerts so you can quickly compare performance across sales channels without manually digging through raw spreadsheets.',
        'venture',
        10
    );

-- Indonesian (id)
INSERT INTO
    cms_public_faqs (
        id,
        lang,
        sub_topic_title,
        question,
        answer,
        role_type,
        sort_order
    )
VALUES
    (
        gen_random_uuid (),
        'id',
        'Operasional POS, Multi-Front & Staf',
        'Bisakah saya menggunakan Lapakita jika tidak menyewa lapak fisik dari platform?',
        'Ya! Bisnis rumahan, cloud kitchen, toko online, atau bisnis yang menyewa ruang di tempat lain dapat menggunakan penuh kasir POS, akun staf tanpa batas, alokasi dana spend-only, pelacakan stok, dan marketplace supplier kami.',
        'venture',
        1
    ),
    (
        gen_random_uuid (),
        'id',
        'Operasional POS, Multi-Front & Staf',
        'Bagaimana cara kerja peran staf, stocker per front, dan allocator?',
        'Anda dapat membuat akun staf tanpa batas dengan izin kustom. Stocker per front mengelola stok dan pembelian khusus untuk front yang ditugaskan, sedangkan Allocator memiliki akses ke seluruh bisnis untuk mengatur stok/produk yang diizinkan per front, memindahkan stok antar front (termasuk koreksi salah beli), dan mengatur alokasi dana spend-only.',
        'venture',
        2
    ),
    (
        gen_random_uuid (),
        'id',
        'Operasional POS, Multi-Front & Staf',
        'Bagaimana cara kerja alokasi dana spend-only dan Allocation Alerts?',
        'Anda dapat mengalokasikan dana spend-only hingga ke level per front maupun level bisnis. Saat saldo alokasi mulai menipis di halaman marketplace supplier, staf dapat mengajukan permintaan tambahan dana yang langsung masuk ke daftar Allocation Alerts untuk Anda setujui.',
        'venture',
        3
    ),
    (
        gen_random_uuid (),
        'id',
        'Pencarian Lapak, Permanensi & Harga Preset',
        'Bagaimana cara kerja Tab Pencarian Permanensi Operasional?',
        'Anda dapat memfilter ruang berdasarkan 3 tingkat operasional: Permanen (ruko independen dengan akses 24/7 & spesifikasi fisik m2), Semi-Permanen (toko mall, food court, dan lapak pasar tradisional yang terikat jam operasional komplek induk), dan Temporer (booth bazaar jangka pendek, spot food truck, dan lapak PKL).',
        'venture',
        4
    ),
    (
        gen_random_uuid (),
        'id',
        'Pencarian Lapak, Permanensi & Harga Preset',
        'Bagaimana cara kerja pencarian Landmark & Radius?',
        'Anda dapat mencari berdasarkan kota atau jalan, atau memasangkan landmark tertentu (seperti universitas, sekolah, atau komplek perkantoran) dengan jarak radius kustom (misal: dalam radius 3 km) untuk menemukan lapak terdekat.',
        'venture',
        5
    ),
    (
        gen_random_uuid (),
        'id',
        'Pencarian Lapak, Permanensi & Harga Preset',
        'Bagaimana cara kerja filter Preset Harga Sewa & Deposit?',
        'Cukup pilih Jenis Bisnis dan tingkat permanensi (Permanen, Semi-Permanen, atau Temporer). Berdasarkan preset valuasi kami, Lapakita menampilkan rentang harga sewa Min–Max dan deposit jaminan yang sesuai dengan jenis bisnis Anda — tanpa perlu menebak modal atau menghitung balik modal secara manual.',
        'venture',
        6
    ),
    (
        gen_random_uuid (),
        'id',
        'Kontrak Sewa, Kunci & Deposit Jaminan',
        'Apa yang terjadi setelah pemilik menyetujui pengajuan sewa saya?',
        'Kontrak digital akan dibuat dengan tarif yang terkunci. Setelah Anda melakukan pembayaran sewa awal dan deposit jaminan melalui Payment Gateway pada atau sebelum tanggal mulai yang dipilih, masa sewa resmi aktif. Jika gagal membayar melewati batas waktu, Pemilik berhak membatalkan pesanan, mengurangi 1 bintang dari rating Tenant Anda, serta mencatat kegagalan bayar pada sistem anti-spam.',
        'venture',
        7
    ),
    (
        gen_random_uuid (),
        'id',
        'Kontrak Sewa, Kunci & Deposit Jaminan',
        'Ke mana dana deposit jaminan saya disimpan?',
        'Deposit Anda disimpan secara aman di rekening Escrow Payment Gateway yang netral — bukan di rekening pribadi pemilik lapak. Deposit akan dikembalikan penuh ke metode pembayaran Anda saat masa sewa berakhir, selama tidak ada denda kunci atau kerusakan fisik properti.',
        'venture',
        8
    ),
    (
        gen_random_uuid (),
        'id',
        'Peringatan Cerdas & Batas Profit',
        'Apa itu Profit Range Guardrail Alerts dan saran diskon?',
        'Anda dapat mengatur target profit minimum dan maksimum per item (dalam persentase modal atau nominal flat). Dengan pass Premium, Lapakita memberi peringatan saat performa penjualan menyarankan penyesuaian harga di dalam rentang profit Anda, serta menyarankan diskon flat/persen saat stok mendekati batas umur simpan.',
        'venture',
        9
    ),
    (
        gen_random_uuid (),
        'id',
        'Peringatan Cerdas & Batas Profit',
        'Apa fungsi Business Analysis Summarizer?',
        'Fitur ini menyajikan ringkasan on-demand atas seluruh front, produk terlaris/lambat, kesehatan stok, dan peringatan harga sehingga Anda dapat membandingkan performa antar channel penjualan dengan cepat.',
        'venture',
        10
    );

-- =============================================================================
-- 3. STALL OWNER OPERATIONS (role_type: 'owner')
-- =============================================================================
-- English (en)
INSERT INTO
    cms_public_faqs (
        id,
        lang,
        sub_topic_title,
        question,
        answer,
        role_type,
        sort_order
    )
VALUES
    (
        gen_random_uuid (),
        'en',
        'Listing Stalls & Tenant Vetting',
        'How do I list a stall or event spot on Lapakita?',
        'From your Owner Dashboard, click ''Add Stall'', select the permanence type (Permanent, Semi-Permanent, or Temporary), fill in specific attributes, upload clear photos, and define rent rates using our built-in Min–Mid–Max preset price range.',
        'owner',
        1
    ),
    (
        gen_random_uuid (),
        'en',
        'Listing Stalls & Tenant Vetting',
        'Can I review applicants before accepting them?',
        'Yes. When a prospective tenant applies, you can inspect their profile rating, previous rental reviews, and proposed business category before clicking ''Approve'' or ''Reject''. Premium users also unlock Tenant Application Approval Analysis.',
        'owner',
        2
    ),
    (
        gen_random_uuid (),
        'en',
        'Listing Stalls & Tenant Vetting',
        'Can I change the rent price during an active lease?',
        'No. Once a lease is approved and signed, the rent and deposit terms are locked for the duration of that contract. You may update listing prices for future tenancies once the current lease expires.',
        'owner',
        3
    ),
    (
        gen_random_uuid (),
        'en',
        'Payments, Overdues & Evictions',
        'How do I receive rent payouts?',
        'Rent payments made by tenants via the Payment Gateway are disbursed automatically to your registered payment method after platform fee deduction.',
        'owner',
        4
    ),
    (
        gen_random_uuid (),
        'en',
        'Payments, Overdues & Evictions',
        'What happens if a tenant is late on rent?',
        'The system tracks payment due dates. Once a deadline passes, a red Overdue badge appears on your dashboard. You retain full manual discretion to grant a grace period, issue reminders, or terminate the contract.',
        'owner',
        5
    ),
    (
        gen_random_uuid (),
        'en',
        'Key Control & Property Damage Claims',
        'Should I replace the door lock between different tenants?',
        'We strongly recommend replacing the lock cylinder/knob set between tenancies for security hygiene. Stall Owners accept all security risks regarding potential duplicate keys if they choose to reuse old lock sets.',
        'owner',
        6
    ),
    (
        gen_random_uuid (),
        'en',
        'Key Control & Property Damage Claims',
        'How do I claim funds from the security deposit for damages?',
        'Upon tenant exit, submit a damage claim via your dashboard with itemized repair costs and timestamped photo evidence. Once verified or agreed upon by the tenant, the claim amount is disbursed from escrow to your registered payment method.',
        'owner',
        7
    ),
    (
        gen_random_uuid (),
        'en',
        'Property Portfolio Analytics',
        'What smart pricing and history tools are available?',
        'All owners get a free preset Min–Mid–Max rent range based on property attributes (permanence, type, placement, facilities, floors, and nearby landmarks). Premium owners unlock Smart Rent Pricing Alerts and Vacancy & Lease History summaries.',
        'owner',
        8
    );

-- Indonesian (id)
INSERT INTO
    cms_public_faqs (
        id,
        lang,
        sub_topic_title,
        question,
        answer,
        role_type,
        sort_order
    )
VALUES
    (
        gen_random_uuid (),
        'id',
        'Pendaftaran Lapak & Seleksi Penyewa',
        'Bagaimana cara memublikasikan lapak atau spot acara di Lapakita?',
        'Dari Dashboard Pemilik Anda, klik ''Tambah Lapak'', pilih jenis permanensi (Permanen, Semi-Permanen, atau Temporer), isi atribut spesifik, unggah foto yang jelas, dan tentukan tarif sewa dengan bantuan preset rentang harga Min–Mid–Max.',
        'owner',
        1
    ),
    (
        gen_random_uuid (),
        'id',
        'Pendaftaran Lapak & Seleksi Penyewa',
        'Bisakah saya meninjau profil pendaftar sebelum menyetujuinya?',
        'Ya. Ketika calon penyewa mengajukan sewa, Anda dapat memeriksa rating profil mereka, ulasan sewa sebelumnya, dan kategori bisnis yang diajukan sebelum mengklik ''Setujui'' atau ''Tolak''. Pengguna Premium juga mendapatkan Analisis Persetujuan Penyewa.',
        'owner',
        2
    ),
    (
        gen_random_uuid (),
        'id',
        'Pendaftaran Lapak & Seleksi Penyewa',
        'Bisakah saya mengubah harga sewa selama masa sewa berlangsung?',
        'Tidak. Setelah kontrak sewa disetujui dan ditandatangani, ketentuan sewa dan deposit terkunci selama durasi kontrak tersebut. Anda dapat memperbarui harga listing untuk penyewaan di masa mendatang setelah kontrak saat ini berakhir.',
        'owner',
        3
    ),
    (
        gen_random_uuid (),
        'id',
        'Pembayaran, Tunggakan & Pengosongan',
        'Bagaimana cara saya menerima pencairan dana sewa?',
        'Pembayaran sewa yang dilakukan oleh penyewa melalui Payment Gateway dicairkan secara otomatis ke metode pembayaran terdaftar Anda setelah dipotong biaya platform.',
        'owner',
        4
    ),
    (
        gen_random_uuid (),
        'id',
        'Pembayaran, Tunggakan & Pengosongan',
        'Apa yang terjadi jika penyewa terlambat membayar sewa?',
        'Sistem melacak tanggal jatuh tempo pembayaran. Begitu batas waktu lewat, lencana Merah Terlambat muncul di dashboard Anda. Anda memiliki hak diskresi penuh untuk memberikan masa tenggang, mengirimkan pengingat, atau mengakhiri kontrak.',
        'owner',
        5
    ),
    (
        gen_random_uuid (),
        'id',
        'Kontrol Kunci & Klaim Kerusakan Properti',
        'Haruskah saya mengganti kunci pintu di antara penyewa yang berbeda?',
        'Kami sangat menyarankan untuk mengganti set silinder/knob kunci di antara penyewa yang berbeda demi kebersihan keamanan. Pemilik Lapak menanggung seluruh risiko keamanan terkait potensi kunci duplikat jika memilih untuk menggunakan kembali set kunci lama.',
        'owner',
        6
    ),
    (
        gen_random_uuid (),
        'id',
        'Kontrol Kunci & Klaim Kerusakan Properti',
        'Bagaimana cara mengklaim dana dari deposit jaminan untuk kerusakan?',
        'Saat penyewa keluar, ajukan klaim kerusakan melalui dashboard Anda beserta rincian biaya perbaikan dan bukti foto berstempel waktu. Setelah diverifikasi atau disetujui oleh penyewa, nominal klaim dicairkan dari escrow ke metode pembayaran terdaftar Anda.',
        'owner',
        7
    ),
    (
        gen_random_uuid (),
        'id',
        'Analitik Portofolio Properti',
        'Alat harga cerdas dan riwayat apa yang tersedia?',
        'Semua pemilik mendapatkan preset rentang harga sewa Min–Mid–Max gratis berdasarkan atribut properti (permanensi, tipe, penempatan, fasilitas, jumlah lantai, dan landmark terdekat). Pemilik Premium mendapatkan Smart Rent Pricing Alerts serta ringkasan Riwayat Kekosongan & Sewa.',
        'owner',
        8
    );

-- =============================================================================
-- 4. SUPPLIER & B2B MARKETPLACE (role_type: 'supplier')
-- =============================================================================
-- English (en)
INSERT INTO
    cms_public_faqs (
        id,
        lang,
        sub_topic_title,
        question,
        answer,
        role_type,
        sort_order
    )
VALUES
    (
        gen_random_uuid (),
        'en',
        'Marketplace Matchmaking & Catalog Rules',
        'How do venture businesses find my products?',
        'Lapakita automatically showcases your product catalog directly inside the procurement dashboard of active SME ventures whose business category matches your wholesale goods. No ad spend is required.',
        'supplier',
        1
    ),
    (
        gen_random_uuid (),
        'en',
        'Marketplace Matchmaking & Catalog Rules',
        'Can I set Minimum Order Quantities (MOQ), tiered pricing, and shelf-life dates?',
        'Yes. You can configure MOQ requirements, volume-based discount tiers, and batch shelf-life dates so expired stock is automatically kept off the marketplace.',
        'supplier',
        2
    ),
    (
        gen_random_uuid (),
        'en',
        'Loyalty Discounts & Regular Buyers',
        'How do loyalty discounts work for non-regular vs. regular buyers?',
        'For non-regular buyers, you can configure automatic discount rules based on order count, total quantity, total spend, or profit contribution. For regular buyers saved to your Regulars list, you can assign personal flat or percentage discounts individually or in bulk — complete with order-count or expiration limits.',
        'supplier',
        3
    ),
    (
        gen_random_uuid (),
        'en',
        'Orders, Reorders & Delivery Disputes',
        'How does the 1-Click Reorder feature work?',
        'Users who save you as a ''Regular Supplier'' can trigger instant reorder requests directly from their POS inventory alerts, giving you predictable recurring orders.',
        'supplier',
        4
    ),
    (
        gen_random_uuid (),
        'en',
        'Orders, Reorders & Delivery Disputes',
        'How do I receive payments for fulfilled orders?',
        'Payments processed through the checkout gateway are disbursed directly to your registered payment method upon order fulfillment confirmation.',
        'supplier',
        5
    ),
    (
        gen_random_uuid (),
        'en',
        'Demand & Supply Analytics',
        'What are Top Missing Stock Opportunities?',
        'Available on the Premium pass, it highlights the top 5–10 stock items commonly held by businesses in your target categories that are not yet in your catalog, helping you expand your wholesale offerings strategically.',
        'supplier',
        6
    );

-- Indonesian (id)
INSERT INTO
    cms_public_faqs (
        id,
        lang,
        sub_topic_title,
        question,
        answer,
        role_type,
        sort_order
    )
VALUES
    (
        gen_random_uuid (),
        'id',
        'Pencocokan Marketplace & Aturan Katalog',
        'Bagaimana bisnis Venture menemukan produk saya?',
        'Lapakita secara otomatis menampilkan katalog produk Anda secara langsung di dalam dashboard pengadaan milik Venture UMKM aktif yang kategori bisnisnya cocok dengan barang grosir Anda. Tanpa perlu biaya iklan.',
        'supplier',
        1
    ),
    (
        gen_random_uuid (),
        'id',
        'Pencocokan Marketplace & Aturan Katalog',
        'Bisakah saya mengatur Minimal Pemesanan (MOQ), harga bertingkat, dan tanggal umur simpan?',
        'Ya. Anda dapat mengonfigurasi MOQ, tingkatan diskon volume, serta tanggal umur simpan (shelf life) per batch sehingga stok yang kedaluwarsa otomatis disembunyikan dari marketplace.',
        'supplier',
        2
    ),
    (
        gen_random_uuid (),
        'id',
        'Diskon Loyalitas & Pembeli Tetap',
        'Bagaimana cara kerja diskon untuk pembeli non-regular dan pembeli tetap (regular)?',
        'Untuk pembeli non-regular, Anda dapat membuat aturan diskon otomatis berdasarkan jumlah pesanan, total kuantitas, total nilai belanja, atau kontribusi profit. Untuk pembeli tetap di daftar Regulars, Anda dapat memberikan diskon personal (flat atau persen) satu per satu atau massal melalui centang — lengkap dengan batas jumlah order atau batas waktu.',
        'supplier',
        3
    ),
    (
        gen_random_uuid (),
        'id',
        'Pesanan, Pemesanan Ulang & Sengketa Pengiriman',
        'Bagaimana cara kerja fitur Pemesanan Ulang 1-Klik?',
        'Pengguna yang menyimpan Anda sebagai ''Supplier Tetap'' dapat memicu permintaan pemesanan ulang instan langsung dari peringatan inventaris POS mereka, memberikan Anda pesanan berulang yang terprediksi.',
        'supplier',
        4
    ),
    (
        gen_random_uuid (),
        'id',
        'Pesanan, Pemesanan Ulang & Sengketa Pengiriman',
        'Bagaimana cara saya menerima pembayaran untuk pesanan yang telah dipenuhi?',
        'Pembayaran yang diproses melalui gateway checkout dicairkan langsung ke metode pembayaran terdaftar Anda setelah konfirmasi pemenuhan pesanan.',
        'supplier',
        5
    ),
    (
        gen_random_uuid (),
        'id',
        'Analitik Permintaan & Penawaran',
        'Apa itu Top Missing Stock Opportunities?',
        'Tersedia pada pass Premium, fitur ini menampilkan 5–10 item stok teratas yang paling umum dimiliki oleh bisnis dalam kategori target Anda tetapi belum ada di katalog Anda, sehingga membantu Anda memperluas penawaran grosir secara terarah.',
        'supplier',
        6
    );