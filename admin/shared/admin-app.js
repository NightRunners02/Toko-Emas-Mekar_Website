(function (global) {
  "use strict";

  var STORAGE_KEY = "mekar_emas_admin_db_v1";

  var SIDEBAR_GROUPS = [
    {
      label: "Ringkasan",
      items: [
        { id: "dashboard", label: "Dashboard", href: "/admin/dashboard/", icon: "grid" }
      ]
    },
    {
      label: "Operasional Toko",
      items: [
        { id: "perhiasan", label: "Katalog Perhiasan", href: "/admin/perhiasan/", icon: "gem" },
        { id: "pesanan", label: "Pesanan & Keranjang", href: "/admin/pesanan/", icon: "bag" },
        { id: "layanan", label: "Jasa Custom & Cuci", href: "/admin/layanan/", icon: "wrench" }
      ]
    },
    {
      label: "Konten Website",
      items: [
        { id: "blog", label: "Blog & Publikasi", href: "/admin/blog/", icon: "file" },
        { id: "testimoni-faq", label: "Testimoni & FAQ", href: "/admin/testimoni-faq/", icon: "message" },
        { id: "tim-partner", label: "Tim & Partner", href: "/admin/tim-partner/", icon: "users" },
        { id: "newsletter", label: "Newsletter", href: "/admin/newsletter/", icon: "mail" }
      ]
    },
    {
      label: "Sistem",
      items: [
        { id: "pengaturan", label: "Pengaturan Toko", href: "/admin/pengaturan/", icon: "settings" }
      ]
    }
  ];

  var ICONS = {
    grid: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/></svg>',
    gem: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M6 3h12l4 6-10 13L2 9z"/><path d="M2 9h20"/><path d="M12 22 8 9l4-6 4 6-4 13z"/></svg>',
    bag: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"/><line x1="3" y1="6" x2="21" y2="6"/><path d="M16 10a4 4 0 0 1-8 0"/></svg>',
    wrench: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.77-3.77a6 6 0 0 1-7.94 7.94l-6.91 6.91a2.12 2.12 0 0 1-3-3l6.91-6.91a6 6 0 0 1 7.94-7.94l-3.76 3.76z"/></svg>',
    file: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg>',
    message: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg>',
    users: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>',
    mail: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"/><polyline points="22,6 12,13 2,6"/></svg>',
    settings: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 1 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 1 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 1 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 1 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>'
  };

  function getDefaultDB() {
    return {
      products: [
        { id: "MK-CN-001", name: "Cincin Couple", category: "Cincin", weightGrams: 15, karat: "16k", material: "Perak", stockQty: 2, priceIdr: 300000, rating: 5.0, imageUrl: "/assets/images/dish/publish1.jpg", active: true },
        { id: "MK-CN-002", name: "Cincin Model Audi", category: "Cincin", weightGrams: 3, karat: "16k", material: "Gold", stockQty: 1, priceIdr: 300000, rating: 4.3, imageUrl: "/assets/images/dish/publish2.jpg", active: true },
        { id: "MK-GL-001", name: "Gelang Kendi", category: "Gelang", weightGrams: 3, karat: "16k", material: "Gold", stockQty: 1, priceIdr: 300000, rating: 4.0, imageUrl: "/assets/images/dish/publish3.jpg", active: true },
        { id: "MK-GL-002", name: "Gelang SI.SE.SA Rolex", category: "Gelang", weightGrams: 15, karat: "18k", material: "Gold", stockQty: 1, priceIdr: 300000, rating: 4.5, imageUrl: "/assets/images/dish/publish4.jpg", active: true },
        { id: "MK-AT-001", name: "Anting Bunga Mekar", category: "Anting", weightGrams: 5, karat: "24k", material: "Gold", stockQty: 1, priceIdr: 300000, rating: 5.0, imageUrl: "/assets/images/dish/publish5.jpg", active: true },
        { id: "MK-AT-002", name: "Anting Klep Wavy", category: "Anting", weightGrams: 5, karat: "22k", material: "Gold", stockQty: 1, priceIdr: 300000, rating: 5.0, imageUrl: "/assets/images/dish/publish6.jpg", active: true }
      ],
      orders: [
        { id: "ORD-24101", customerName: "Rina Sulastri", phone: "+62 812-3401-8890", type: "Pembelian Katalog", itemsSummary: "1x Cincin Couple (16k Perak)", totalIdr: 300000, status: "completed", createdAt: "2024-10-27" },
        { id: "ORD-24102", customerName: "Andi Pratama", phone: "+62 813-5520-1142", type: "Jasa Custom", itemsSummary: "Custom Cincin Model Audi 18K (Ukuran 14)", totalIdr: 1450000, status: "processing", createdAt: "2024-10-28" },
        { id: "ORD-24103", customerName: "Mira Trisna", phone: "+62 852-9012-4410", type: "Jasa Cuci", itemsSummary: "Cuci & Chrome Gelang SI.SE.SA Rolex", totalIdr: 75000, status: "pending", createdAt: "2024-10-29" },
        { id: "ORD-24104", customerName: "Budiono Siregar", phone: "+62 811-7782-3301", type: "Pesanan Grosir", itemsSummary: "5x Anting Bunga Mekar 24K", totalIdr: 1500000, status: "completed", createdAt: "2024-10-30" }
      ],
      services: [
        {
          id: "SRV-CUSTOM",
          title: "Jasa Custom",
          duration: "3 - 7 Hari Kerja",
          basePriceIdr: 350000,
          imageUrl: "/assets/images/Jasa/custom.jpg",
          summary: "Perancangan perhiasan eksklusif sesuai desain, ukuran, kadar emas 8K/10K/18K/24K atau perak 925, serta pilihan batu permata.",
          active: true
        },
        {
          id: "SRV-CUCI",
          title: "Jasa Cuci",
          duration: "1 - 2 Jam",
          basePriceIdr: 50000,
          imageUrl: "/assets/images/Jasa/cuci.jpg",
          summary: "Pembersihan profesional, pemolesan goresan halus, servis, dan chrome emas/perak untuk mengembalikan kilau perhiasan.",
          active: true
        }
      ],
      blogs: [
        {
          id: "BLG-01",
          title: "Cincin Couple",
          publishedDate: "2024-10-27",
          imageUrl: "/assets/images/blog/publish1.jpg",
          excerpt: "Cincin Couple, sepasang cincin eksklusif dengan desain unik, hanya tersedia dalam jumlah terbatas, simbol cinta dan komitmen yang istimewa untuk pasangan.",
          published: true
        },
        {
          id: "BLG-02",
          title: "Gelang SI.SE.SA Rolex",
          publishedDate: "2024-06-25",
          imageUrl: "/assets/images/blog/publish2.jpg",
          excerpt: "Gelang SI.SE.SA Rolex adalah aksesori mewah yang menggabungkan desain elegan dan kualitas tinggi, cocok untuk mereka yang mengutamakan kemewahan dan gaya.",
          published: true
        },
        {
          id: "BLG-03",
          title: "Cincin Model Audi",
          publishedDate: "2024-06-25",
          imageUrl: "/assets/images/blog/publish3.jpg",
          excerpt: "Cincin Model Audi adalah cincin dengan desain unik terinspirasi dari keanggunan dan gaya khas Audi. Memadukan kesan modern dan elegan.",
          published: true
        }
      ],
      testimonials: [
        { id: "TST-01", customerName: "Rina Sulastri", ratingPercent: 85, quote: "Pengalaman berbelanja di Emas Mekar sangat menyenangkan! Pelayanan yang ramah dan informatif.", published: true },
        { id: "TST-02", customerName: "Andi Pratama", ratingPercent: 80, quote: "Toko Emas Mekar selalu memberikan yang terbaik. Harga yang kompetitif dan desain yang elegan.", published: true },
        { id: "TST-03", customerName: "Mira Trisna", ratingPercent: 89, quote: "Emas Mekar adalah tempat terbaik untuk membeli perhiasan emas. Saya membeli kalung dan gelang di sini.", published: true },
        { id: "TST-04", customerName: "Budiono Siregar", ratingPercent: 100, quote: "Saya sudah beberapa kali membeli perhiasan di Emas Mekar, dan selalu puas.", published: true }
      ],
      faqs: [
        { id: "FAQ-01", question: "Apakah bisa beli eceran atau harus grosir?", answer: "Anda bisa membeli eceran atau grosiran di toko kami.", published: true },
        { id: "FAQ-02", question: "Apakah disini bisa custom model sendiri?", answer: "Bisa, kami membuka layanan custom yang sesuai dengan model yang diinginkan.", published: true },
        { id: "FAQ-03", question: "Apakah toko ini terpercaya?", answer: "Sangat terpercaya karena tenaga kami telah teruji dengan pengalaman belasan tahun di bidangnya.", published: true },
        { id: "FAQ-04", question: "Apakah tersedia disemua platform?", answer: "Kami memiliki 2 platform resmi by Instagram dan WhatsApp.", published: true },
        { id: "FAQ-05", question: "Apakah ada jasa servis dan lain-lain atau hanya custom saja?", answer: "Kami melayani jasa servis, chrome emas, perak.", published: true },
        { id: "FAQ-06", question: "Berapa kadar yang digunakan untuk emas dan perak?", answer: "Kadar emas adalah 8K, 10K dan 18K termasuk 24K, sedangkan perak menggunakan kadar 92,5% (925).", published: true }
      ],
      team: [
        { id: "TIM-01", name: "Marita Araouf Prasetyo", role: "CO - Founder", photoUrl: "/assets/images/Tim/prasetyo.jpg", facebook: "#", instagram: "#", youtube: "#" },
        { id: "TIM-02", name: "Mahrus Mahbubi", role: "UI/UX", photoUrl: "/assets/images/Tim/oby.jpg", facebook: "#", instagram: "#", youtube: "#" },
        { id: "TIM-03", name: "Khairy Zhafran H. Kastella", role: "Frontend", photoUrl: "/assets/images/Tim/night.png", facebook: "https://www.facebook.com/khairy.zhafran.315", instagram: "https://www.instagram.com/catfun0202", youtube: "https://www.youtube.com/@khairyzhafran7018" },
        { id: "TIM-04", name: "Deysen", role: "Backend", photoUrl: "/assets/images/Tim/deysen.jpeg", facebook: "#", instagram: "#", youtube: "#" },
        { id: "TIM-05", name: "M. Asfar Aslam", role: "Quality Assurance", photoUrl: "/assets/images/Tim/asfar.jpeg", facebook: "#", instagram: "#", youtube: "#" },
        { id: "TIM-06", name: "M. Ahdan Fauzan", role: "Report", photoUrl: "/assets/images/Tim/ahdan.jpeg", facebook: "#", instagram: "#", youtube: "#" }
      ],
      partners: [
        { id: "PRT-01", name: "Partner B1", logoUrl: "/assets/images/brands/b1.png", active: true },
        { id: "PRT-02", name: "Partner B2", logoUrl: "/assets/images/brands/b2.png", active: true },
        { id: "PRT-03", name: "Partner A2", logoUrl: "/assets/images/brands/a2.png", active: true },
        { id: "PRT-04", name: "Partner A3", logoUrl: "/assets/images/brands/a3.png", active: true },
        { id: "PRT-05", name: "Partner A4", logoUrl: "/assets/images/brands/a4.png", active: true }
      ],
      subscribers: [
        { id: "SUB-101", email: "rina.sulastri@example.com", source: "Website Footer", status: "active", subscribedAt: "2024-10-20" },
        { id: "SUB-102", email: "andi.pratama@example.com", source: "Website Footer", status: "active", subscribedAt: "2024-10-24" },
        { id: "SUB-103", email: "mira.trisna@example.com", source: "Website Footer", status: "active", subscribedAt: "2024-10-27" }
      ],
      settings: {
        storeName: "Toko Emas Mekar",
        tagline: "Kilau Kepercayaan, Investasi Berharga!",
        phone: "+62 81256653063",
        whatsappUrl: "https://wa.me/+6281256653063",
        instagramHandle: "@tokoemasmekar",
        instagramUrl: "https://www.instagram.com/tokoemasmekar",
        openingHoursId: "Senin - Minggu : 00:00 - 23:59 WITA",
        openingHoursEn: "Every Day 00:00 AM - 12:00 PM",
        goldKarats: "8K, 10K, 16K, 18K, 22K, 24K",
        silverPurity: "92,5% (925)",
        featuredHighlight: "Cincin Permata",
        mapsPreviewImage: "/assets/images/bt1.png"
      }
    };
  }

  function getDB() {
    try {
      var raw = localStorage.getItem(STORAGE_KEY);
      if (!raw) {
        var initial = getDefaultDB();
        localStorage.setItem(STORAGE_KEY, JSON.stringify(initial));
        return initial;
      }
      var parsed = JSON.parse(raw);
      var defaults = getDefaultDB();
      return Object.assign({}, defaults, parsed);
    } catch (e) {
      return getDefaultDB();
    }
  }

  function saveDB(db) {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(db));
  }

  function resetDB() {
    var fresh = getDefaultDB();
    saveDB(fresh);
    return fresh;
  }

  function escapeHTML(str) {
    return String(str == null ? "" : str)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
  }

  function formatIDR(num) {
    var value = Number(num) || 0;
    return "IDR " + value.toLocaleString("id-ID");
  }

  function showToast(message) {
    var el = document.getElementById("admin-toast");
    if (!el) {
      el = document.createElement("div");
      el.id = "admin-toast";
      el.className = "toast-banner";
      document.body.appendChild(el);
    }
    el.textContent = message;
    el.classList.add("is-visible");
    clearTimeout(el._timer);
    el._timer = setTimeout(function () {
      el.classList.remove("is-visible");
    }, 2600);
  }

  function downloadFile(filename, content, mimeType) {
    var blob = new Blob([content], { type: mimeType });
    var url = URL.createObjectURL(blob);
    var a = document.createElement("a");
    a.href = url;
    a.download = filename;
    document.body.appendChild(a);
    a.click();
    a.remove();
    URL.revokeObjectURL(url);
  }

  var AUTH_KEY = "mekar_admin_session_v1";

  function getAuthUser() {
    try {
      var raw = localStorage.getItem(AUTH_KEY) || sessionStorage.getItem(AUTH_KEY);
      return raw ? JSON.parse(raw) : null;
    } catch (e) {
      return null;
    }
  }

  function setAuthUser(user, remember) {
    var str = JSON.stringify(user);
    if (remember) {
      localStorage.setItem(AUTH_KEY, str);
      sessionStorage.removeItem(AUTH_KEY);
    } else {
      sessionStorage.setItem(AUTH_KEY, str);
      localStorage.removeItem(AUTH_KEY);
    }
  }

  function clearAuthUser() {
    try {
      localStorage.removeItem(AUTH_KEY);
      sessionStorage.removeItem(AUTH_KEY);
    } catch (e) {}
  }

  function login(email, password, remember) {
    var cleanEmail = (email || "").trim().toLowerCase();
    var cleanPass = (password || "").trim();

    if (!cleanEmail || !cleanPass) {
      return { success: false, message: "Email dan kata sandi wajib diisi." };
    }

    // Default admin or any admin format
    if (cleanPass.length < 6) {
      return { success: false, message: "Kata sandi minimal 6 karakter. Gunakan admin123." };
    }

    var userName = "Administrator";
    if (cleanEmail.indexOf("@") !== -1) {
      var prefix = cleanEmail.split("@")[0];
      userName = prefix.charAt(0).toUpperCase() + prefix.slice(1);
    }

    var userObj = {
      email: cleanEmail,
      name: userName,
      role: "Super Admin",
      loggedInAt: new Date().toISOString()
    };

    setAuthUser(userObj, remember);
    return { success: true, user: userObj };
  }

  function logout() {
    clearAuthUser();
    window.location.href = "/admin/login/";
  }

  function exportCSV(filename, headers, rows) {
    var csvRows = [headers.join(",")];
    rows.forEach(function (row) {
      var line = row.map(function (cell) {
        var text = String(cell == null ? "" : cell).replace(/"/g, '""');
        return '"' + text + '"';
      }).join(",");
      csvRows.push(line);
    });
    downloadFile(filename, csvRows.join("\n"), "text/csv;charset=utf-8;");
  }

  function mountShell(opts) {
    // Authentication guard (unless explicitly set to false)
    var currentUser = getAuthUser();
    if (opts.requireAuth !== false && !currentUser) {
      var currentPath = window.location.pathname;
      window.location.replace("/admin/login/?redirect=" + encodeURIComponent(currentPath));
      return;
    }

    var activeId = opts.activeId;
    var breadcrumb = opts.breadcrumb || "Dashboard";
    var headerActionHtml = opts.headerActionHtml || "";

    var navHtml = SIDEBAR_GROUPS.map(function (group) {
      var links = group.items.map(function (item) {
        var activeClass = item.id === activeId ? " is-active" : "";
        return (
          '<li><a href="' + item.href + '" class="nav-link' + activeClass + '">' +
          (ICONS[item.icon] || "") +
          '<span>' + escapeHTML(item.label) + '</span>' +
          '</a></li>'
        );
      }).join("");
      return '<div><div class="nav-group-label">' + escapeHTML(group.label) + '</div><ul class="nav-list">' + links + '</ul></div>';
    }).join("");

    var sidebarHtml =
      '<div class="sidebar-overlay" id="sidebar-overlay"></div>' +
      '<aside class="admin-sidebar" id="admin-sidebar">' +
      '  <div class="sidebar-brand">' +
      '    <img src="/assets/images/MEKAR JEWRLY 2-01.png" alt="Logo Toko Emas Mekar">' +
      '    <span class="sidebar-brand-title">Toko Emas Mekar</span>' +
      '  </div>' +
      '  <nav class="sidebar-nav" aria-label="Menu Admin">' + navHtml + '</nav>' +
      '  <div class="sidebar-footer" style="display:flex;flex-direction:column;gap:8px;">' +
      '    <a href="/" class="sidebar-store-link">' +
      '      <span>Buka Website Toko</span>' +
      '      <span aria-hidden="true">&#8599;</span>' +
      '    </a>' +
      '    <button type="button" class="sidebar-store-link" id="sidebar-logout-btn" style="background:transparent;cursor:pointer;text-align:left;width:100%;color:var(--status-red);">' +
      '      <span>Keluar (Logout)</span>' +
      '      <span aria-hidden="true">&times;</span>' +
      '    </button>' +
      '  </div>' +
      '</aside>';

    var userDisplayName = currentUser ? (currentUser.name || currentUser.email) : "Admin";
    var userRole = currentUser ? (currentUser.role || "Staf") : "";

    var topbarHtml =
      '<header class="admin-topbar">' +
      '  <div class="topbar-left">' +
      '    <button type="button" class="mobile-menu-btn" id="mobile-menu-btn" aria-label="Buka menu">' +
      '      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="3" y1="6" x2="21" y2="6"/><line x1="3" y1="12" x2="21" y2="12"/><line x1="3" y1="18" x2="21" y2="18"/></svg>' +
      '    </button>' +
      '    <div class="breadcrumbs">' +
      '      <span>Admin</span>' +
      '      <span aria-hidden="true">/</span>' +
      '      <strong>' + escapeHTML(breadcrumb) + '</strong>' +
      '    </div>' +
      '  </div>' +
      '  <div class="topbar-actions">' +
      '    <a href="/" class="btn btn-secondary btn-sm">Lihat Website</a>' +
      headerActionHtml +
      '    <div class="topbar-user" style="display:flex;align-items:center;gap:8px;padding-left:10px;border-left:1px solid var(--border-hairline);">' +
      '      <span style="font-size:12.5px;color:var(--text-secondary);font-weight:500;">' +
      '        <strong style="color:var(--text-primary);">' + escapeHTML(userDisplayName) + '</strong>' +
      (userRole ? ' <span class="item-meta">(' + escapeHTML(userRole) + ')</span>' : '') +
      '      </span>' +
      '      <button type="button" class="btn btn-secondary btn-sm" id="topbar-logout-btn" title="Keluar dari akun admin" style="gap:5px;padding:0 9px;">' +
      '        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>' +
      '        <span>Keluar</span>' +
      '      </button>' +
      '    </div>' +
      '  </div>' +
      '</header>';

    var shell = document.getElementById("admin-shell");
    var pageContent = document.getElementById("page-content");
    if (!shell || !pageContent) return;

    var mainEl = document.createElement("div");
    mainEl.className = "admin-main";
    mainEl.innerHTML = topbarHtml;

    var contentWrap = document.createElement("main");
    contentWrap.className = "admin-content";
    while (pageContent.firstChild) {
      contentWrap.appendChild(pageContent.firstChild);
    }
    pageContent.remove();
    mainEl.appendChild(contentWrap);

    shell.innerHTML = sidebarHtml;
    shell.appendChild(mainEl);

    var sidebar = document.getElementById("admin-sidebar");
    var overlay = document.getElementById("sidebar-overlay");
    var menuBtn = document.getElementById("mobile-menu-btn");

    function closeSidebar() {
      sidebar.classList.remove("is-open");
      overlay.classList.remove("is-open");
    }

    if (menuBtn) {
      menuBtn.addEventListener("click", function () {
        sidebar.classList.toggle("is-open");
        overlay.classList.toggle("is-open");
      });
    }
    if (overlay) {
      overlay.addEventListener("click", closeSidebar);
    }

    var topbarLogout = document.getElementById("topbar-logout-btn");
    var sidebarLogout = document.getElementById("sidebar-logout-btn");
    if (topbarLogout) topbarLogout.addEventListener("click", logout);
    if (sidebarLogout) sidebarLogout.addEventListener("click", logout);
  }

  global.MekarAdmin = {
    STORAGE_KEY: STORAGE_KEY,
    AUTH_KEY: AUTH_KEY,
    SIDEBAR_GROUPS: SIDEBAR_GROUPS,
    getDB: getDB,
    saveDB: saveDB,
    resetDB: resetDB,
    getAuthUser: getAuthUser,
    setAuthUser: setAuthUser,
    clearAuthUser: clearAuthUser,
    login: login,
    logout: logout,
    escapeHTML: escapeHTML,
    formatIDR: formatIDR,
    showToast: showToast,
    downloadFile: downloadFile,
    exportCSV: exportCSV,
    mountShell: mountShell
  };
})(window);
