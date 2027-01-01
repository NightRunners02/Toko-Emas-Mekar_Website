# Toko Emas Mekar — Website & Admin Dashboard

Platform web resmi **Toko Emas Mekar** yang terdiri dari etalase storefront publik dan **Admin Dashboard** modular (setiap menu sidebar ditempatkan pada folder masing-masing), dilengkapi konfigurasi routing [`netlify.toml`](./netlify.toml) serta skema database PostgreSQL siap pakai untuk **Supabase** di [`database/supabase_schema.sql`](./database/supabase_schema.sql).

---

## Daftar Isi

- [Fitur Utama](#fitur-utama)
- [Struktur Folder & Navigasi Sidebar](#struktur-folder--navigasi-sidebar)
- [Skema Database Supabase](#skema-database-supabase)
- [Cara Menjalankan & Deploy](#cara-menjalankan--deploy)
- [Daftar Pustaka (Dapus)](#daftar-pustaka-dapus)

---

## Fitur Utama

- **Storefront Publik ([`index.html`](./index.html))**: Menampilkan hero koleksi unggulan (*Cincin Permata*), partner perusahaan, profil toko (emas 8K, 10K, 16K, 18K, 22K, 24K & perak 925), video proses pembuatan, katalog filter interaktif (*Semua, Cincin, Gelang, Anting*), layanan *Jasa Custom* & *Jasa Cuci*, lokasi Google Maps, tim, testimoni pelanggan, FAQ, blog publikasi, newsletter, serta keranjang belanja yang terhubung dengan dashboard admin.
- **Dashboard Admin Modular (`/admin/*`)**: Setiap item sidebar memiliki foldernya sendiri dan berbagi shell navigasi serta penyimpanan data di [`admin/shared/`](./admin/shared/admin-app.js).
- **Routing Netlify & Express**: Mendukung URL bersih dan *redirect rules* baik saat dijalankan dengan `node server.js` maupun saat dideploy ke Netlify via [`netlify.toml`](./netlify.toml).
- **Skema Supabase PostgreSQL**: 12 tabel ternormalisasi lengkap dengan *Row Level Security (RLS)*, *trigger* `updated_at`, dan data awal (*seed data*).

---

## Struktur Folder & Navigasi Sidebar

```text
.
├── index.html                      # Halaman utama storefront Toko Emas Mekar
├── netlify.toml                    # Konfigurasi routing & header keamanan Netlify
├── server.js                       # Server Node.js + Express (port 3000)
├── package.json                    # Dependensi & skrip npm
├── metadata.json                   # Metadata aplikasi
├── README.md                       # Dokumentasi proyek & Daftar Pustaka
├── LICENSE.txt                     # Lisensi proyek
│
├── assets/                         # Aset statis storefront publik
│   ├── css/                        # Bootstrap, Swiper, Fancybox, fonts.css, unicons.css & style.css
│   ├── js/                         # Vendor JS & main.js
│   ├── fonts/                      # Self-hosted WOFF2 fonts (Poppins, Playfair, Plus Jakarta Sans, Unicons)
│   └── images/                     # Foto produk, jasa, tim, brand & video
│
├── checkout/
│   └── index.html                  # Halaman Checkout & Preview Barang yang Dibeli
│
├── syarat-ketentuan/
│   └── index.html                  # Syarat & Ketentuan (S&K) Transaksi & Buyback Perhiasan
│
├── kebijakan-privasi/
│   └── index.html                  # Kebijakan Privasi (UU PDP No. 27 Tahun 2022)
│
├── kebijakan-cookie/
│   └── index.html                  # Kebijakan Cookie & Pengelolaan Local Storage
│
├── database/
│   └── supabase_schema.sql         # Skema SQL PostgreSQL + RLS + Seed Data Supabase
│
└── admin/                          # Dashboard Admin (1 folder per menu sidebar + login)
    ├── index.html                  # Router otomatis (ke /admin/dashboard/ atau /admin/login/)
    ├── login/index.html            # Halaman Login Admin Toko Emas Mekar
    ├── shared/                     # CSS & JS inti bersama (sidebar, session auth, store, helper)
    │   ├── admin.css
    │   └── admin-app.js
    ├── dashboard/index.html        # Sidebar 1: Ringkasan & KPI Toko
    ├── perhiasan/index.html        # Sidebar 2: Katalog Perhiasan (CRUD + Ekspor CSV)
    ├── pesanan/index.html          # Sidebar 3: Pesanan, Keranjang & Status
    ├── layanan/index.html          # Sidebar 4: Jasa Custom & Jasa Cuci
    ├── blog/index.html             # Sidebar 5: Blog & Publikasi Terbaru
    ├── testimoni-faq/index.html    # Sidebar 6: Testimoni Pelanggan & FAQ
    ├── tim-partner/index.html      # Sidebar 7: Tim Kami & Brand Partner
    ├── newsletter/index.html       # Sidebar 8: Pelanggan Newsletter
    └── pengaturan/index.html       # Sidebar 9: Pengaturan Toko, Kontak & Backup
```

### Tautan Cepat Folder Admin & Kredensial

| Menu Admin | Rute URL | File Sumber | Keterangan |
|---|---|---|---|
| **Login Admin** | `/admin/login` | [admin/login/index.html](./admin/login/index.html) | Akun bawaan: `admin@tokomekaremas.com` / `admin123` |
| Dashboard | `/admin/dashboard` | [admin/dashboard/index.html](./admin/dashboard/index.html) | Ringkasan statistik & KPI toko |
| Katalog Perhiasan | `/admin/perhiasan` | [admin/perhiasan/index.html](./admin/perhiasan/index.html) | Manajemen Cincin, Gelang, Anting |
| Pesanan & Keranjang | `/admin/pesanan` | [admin/pesanan/index.html](./admin/pesanan/index.html) | Status pesanan & rincian checkout |
| Jasa Custom & Cuci | `/admin/layanan` | [admin/layanan/index.html](./admin/layanan/index.html) | Manajemen tarif dasar & estimasi servis |
| Blog & Publikasi | `/admin/blog` | [admin/blog/index.html](./admin/blog/index.html) | Publikasi artikel inspirasi & koleksi |
| Testimoni & FAQ | `/admin/testimoni-faq` | [admin/testimoni-faq/index.html](./admin/testimoni-faq/index.html) | Ulasan pelanggan & FAQ website |
| Tim & Partner | `/admin/tim-partner` | [admin/tim-partner/index.html](./admin/tim-partner/index.html) | Profil tim toko & logo mitra perusahaan |
| Newsletter | `/admin/newsletter` | [admin/newsletter/index.html](./admin/newsletter/index.html) | Daftar email pelanggan berlangganan |
| Pengaturan Toko | `/admin/pengaturan` | [admin/pengaturan/index.html](./admin/pengaturan/index.html) | Identitas toko, kontak, backup & Supabase |

---

## Skema Database Supabase

File [`database/supabase_schema.sql`](./database/supabase_schema.sql) berisi skema lengkap dan skrip migrasi yang 100% *idempotent* untuk dijalankan di **Supabase SQL Editor**:

1. Buka proyek Anda di [Supabase Dashboard](https://supabase.com/dashboard).
2. Masuk ke menu **SQL Editor** → **New Query**.
3. Salin seluruh isi [`database/supabase_schema.sql`](./database/supabase_schema.sql) lalu klik **Run**.
4. **Fitur & Keunggulan Skrip**:
   - **Idempotent & Aman**: Menggunakan `ALTER TABLE IF NOT EXISTS` dan `DROP POLICY IF EXISTS` sehingga aman di-run berulang kali tanpa error duplikasi atau benturan kolom (`o.shipping_method`).
   - **Tabel Lengkap**: `profiles`, `admin_users`, `categories`, `products`, `services`, `orders`, `order_items`, `blog_posts`, `testimonials`, `faqs`, `team_members`, `brand_partners`, `newsletter_subscribers`, dan `store_settings`.
   - **View & RPC Terintegrasi**: View [`v_order_checkout_summary`](./database/supabase_schema.sql) untuk pratinjau barang pesanan, fungsi transaksi atomik `create_checkout_order(...)`, dan fungsi verifikasi login admin `verify_admin_credentials(...)`.
   - **Seed Data Otomatis**: Dilengkapi akun admin bawaan (`admin@tokomekaremas.com` / `admin123`), produk katalog awal, layanan, testimoni, FAQ, dan profil tim resmi.

---

## Cara Menjalankan & Deploy

### 1. Menjalankan Secara Lokal (Node.js)

```bash
npm install
npm run dev
```

Akses aplikasi di browser:
- **Storefront**: `http://localhost:3000/`
- **Admin Dashboard**: `http://localhost:3000/admin/dashboard/`

### 2. Deploy ke Netlify

Proyek ini sudah dilengkapi [`netlify.toml`](./netlify.toml) dengan *redirect rules* SPA dan header cache untuk seluruh rute storefront, halaman hukum, maupun folder admin:

- Hubungkan repositori Anda ke Netlify, atau deploy via Netlify CLI:
  ```bash
  npx netlify deploy --prod
  ```

---

## Daftar Pustaka (Dapus)

Berikut adalah daftar referensi resmi, pustaka (*library*), dokumentasi, dan sumber daya yang digunakan dalam pengembangan website dan dashboard admin Toko Emas Mekar (klik tautan untuk membuka):

1. **Bootstrap 5 Documentation** — Framework CSS responsif untuk layout grid storefront: [https://getbootstrap.com/docs/5.0/getting-started/introduction/](https://getbootstrap.com/docs/5.0/getting-started/introduction/)
2. **jQuery API Documentation** — Manipulasi DOM dan integrasi plugin interaktif storefront: [https://api.jquery.com/](https://api.jquery.com/)
3. **GSAP & ScrollTrigger (GreenSock)** — Animasi transisi tab filter dan pemicu scroll header: [https://gsap.com/docs/v3/](https://gsap.com/docs/v3/)
4. **SwiperJS Documentation** — Slider responsif untuk tim dan galeri lokasi: [https://swiperjs.com/swiper-api](https://swiperjs.com/swiper-api)
5. **MixItUp Documentation** — Penyaringan kategori katalog perhiasan (*Cincin, Gelang, Anting*): [https://www.kunkalabs.com/mixitup/docs/get-started/](https://www.kunkalabs.com/mixitup/docs/get-started/)
6. **Fancybox Documentation** — Lightbox video proses pembuatan & pratinjau gambar: [https://fancyapps.com/fancybox/](https://fancyapps.com/fancybox/)
7. **Parallax.js (Matthew Wagerfield)** — Efek paralaks interaktif pada banner utama: [https://github.com/wagerfield/parallax](https://github.com/wagerfield/parallax)
8. **Iconscout Unicons & Font Awesome** — Ikon antarmuka storefront: [https://iconscout.com/unicons](https://iconscout.com/unicons) & [https://fontawesome.com/docs](https://fontawesome.com/docs)
9. **Google Fonts (Playfair Display, Poppins, Plus Jakarta Sans, JetBrains Mono)** — Tipografi editorial toko & tabular dashboard admin: [https://fonts.google.com/](https://fonts.google.com/)
10. **Express.js Documentation** — Server statis dan routing lokal Node.js: [https://expressjs.com/](https://expressjs.com/)
11. **Vercel Project Configuration (`vercel.json`)** — Dokumentasi rewrites, `cleanUrls`, dan header keamanan: [https://vercel.com/docs/projects/project-configuration](https://vercel.com/docs/projects/project-configuration)
12. **Supabase PostgreSQL & Row Level Security Docs** — Referensi skema database, trigger `updated_at`, dan kebijakan RLS: [https://supabase.com/docs/guides/database/postgres/row-level-security](https://supabase.com/docs/guides/database/postgres/row-level-security)
13. **MDN Web Docs — Web Storage API (`localStorage`)** — Sinkronisasi data lokal antara storefront dan dashboard admin: [https://developer.mozilla.org/en-US/docs/Web/API/Window/localStorage](https://developer.mozilla.org/en-US/docs/Web/API/Window/localStorage)
14. **Repositori Asal Proyek** — NightRunners02 / Toko-Emas-Mekar_Website: [https://github.com/NightRunners02/Toko-Emas-Mekar_Website](https://github.com/NightRunners02/Toko-Emas-Mekar_Website)
