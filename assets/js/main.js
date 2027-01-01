$(document).ready(function ($) {
    "use strict";

    var book_table = new Swiper(".book-table-img-slider", {
        slidesPerView: 1,
        spaceBetween: 20,
        loop: true,
        autoplay: {
            delay: 3000,
            disableOnInteraction: false,
        },
        speed: 2000,
        effect: "coverflow",
        coverflowEffect: {
            rotate: 3,
            stretch: 2,
            depth: 100,
            modifier: 5,
            slideShadows: false,
        },
        loopAdditionSlides: true,
        navigation: {
            nextEl: ".swiper-button-next",
            prevEl: ".swiper-button-prev",
        },
        pagination: {
            el: ".swiper-pagination",
            clickable: true,
        },
    });

    var team_slider = new Swiper(".team-slider", {
        slidesPerView: 3,
        spaceBetween: 30,
        loop: true,
        autoplay: {
            delay: 3000,
            disableOnInteraction: false,
        },
        speed: 2000,

        navigation: {
            nextEl: ".swiper-button-next",
            prevEl: ".swiper-button-prev",
        },
        pagination: {
            el: ".swiper-pagination",
            clickable: true,
        },
        breakpoints: {
            0: {
                slidesPerView: 1.2,
            },
            768: {
                slidesPerView: 2,
            },
            992: {
                slidesPerView: 3,
            },
            1200: {
                slidesPerView: 3,
            },
        },
    });

    jQuery(".filters").on("click", function () {
        jQuery("#menu-dish").removeClass("bydefault_show");
    });
    $(function () {
        var filterList = {
            init: function () {
                $("#menu-dish").mixItUp({
                    selectors: {
                        target: ".dish-box-wp",
                        filter: ".filter",
                    },
                    animation: {
                        effects: "fade",
                        easing: "ease-in-out",
                    },
                    load: {
                        filter: ".all, .breakfast, .lunch, .dinner",
                    },
                });
            },
        };
        filterList.init();
    });

    jQuery(".menu-toggle").click(function () {
        jQuery(".main-navigation").toggleClass("toggled");
    });

    jQuery(".header-menu ul li a").click(function () {
        jQuery(".main-navigation").removeClass("toggled");
    });

    gsap.registerPlugin(ScrollTrigger);

    var elementFirst = document.querySelector('.site-header');
    ScrollTrigger.create({
        trigger: "body",
        start: "30px top",
        end: "bottom bottom",

        onEnter: () => myFunction(),
        onLeaveBack: () => myFunction(),
    });

    function myFunction() {
        elementFirst.classList.toggle('sticky_head');
    }

    var scene = $(".js-parallax-scene").get(0);
    if (scene) {
        var parallaxInstance = new Parallax(scene);
    }

    // Storefront <-> Admin shared state sync (localStorage)
    var STORAGE_KEY = "mekar_emas_admin_db_v1";
    var CART_KEY = "mekar_emas_cart_v1";

    function loadCart() {
        try {
            return JSON.parse(localStorage.getItem(CART_KEY) || "[]");
        } catch (e) {
            return [];
        }
    }

    function saveCart(cart) {
        localStorage.setItem(CART_KEY, JSON.stringify(cart));
        updateCartBadge(cart);
    }

    function updateCartBadge(cart) {
        var total = cart.reduce(function (sum, item) { return sum + (item.qty || 1); }, 0);
        $(".cart-number").text(total);
    }

    function showToast(msg, actionHref, actionLabel) {
        var existing = document.getElementById("mekar-store-toast");
        if (existing) existing.remove();
        var toast = document.createElement("div");
        toast.id = "mekar-store-toast";
        toast.style.cssText = "position:fixed;bottom:24px;right:24px;z-index:9999;background:#0d0d25;color:#fff;padding:12px 18px;border-radius:12px;font-size:14px;display:flex;align-items:center;gap:14px;box-shadow:0 10px 25px rgba(0,0,0,0.22);transition:opacity 0.3s;";
        var textSpan = document.createElement("span");
        textSpan.textContent = msg;
        toast.appendChild(textSpan);
        if (actionHref) {
            var link = document.createElement("a");
            link.href = actionHref;
            link.textContent = actionLabel || "Checkout";
            link.style.cssText = "background:#ff8243;color:#fff;padding:5px 12px;border-radius:8px;font-weight:600;font-size:12.5px;white-space:nowrap;";
            toast.appendChild(link);
        }
        document.body.appendChild(toast);
        setTimeout(function () {
            toast.style.opacity = "0";
            setTimeout(function () { toast.remove(); }, 300);
        }, 3600);
    }

    updateCartBadge(loadCart());

    $(".dish-add-btn").on("click", function () {
        var box = $(this).closest(".dish-box");
        var title = box.find(".dish-title .h3-title").text().trim();
        var weightKarat = box.find(".dish-title p").text().trim();
        var material = box.find(".dish-info ul li:first-child b").text().trim();
        var imageUrl = box.find(".dist-img img").attr("src") || "assets/images/dish/publish1.jpg";
        var normalizedImg = imageUrl.charAt(0) === "/" ? imageUrl : "/" + imageUrl;
        var priceText = box.find(".dist-bottom-row b").text().trim();
        var priceNum = parseInt(priceText.replace(/[^0-9]/g, ""), 10) || 300000;
        var weightMatch = weightKarat.match(/([\d.]+)/);
        var karatMatch = weightKarat.match(/\(([^)]+)\)/);

        var cart = loadCart();
        var found = cart.find(function (c) { return c.name === title; });
        if (found) {
            found.qty += 1;
        } else {
            cart.push({
                name: title,
                specs: weightKarat + (material ? " · " + material : ""),
                weightGrams: weightMatch ? parseFloat(weightMatch[1]) : null,
                karat: karatMatch ? karatMatch[1] : null,
                material: material || "Gold",
                imageUrl: normalizedImg,
                price: priceNum,
                qty: 1
            });
        }
        saveCart(cart);
        showToast(title + " ditambahkan", "/checkout/", "Checkout →");
    });

    $(".newsletter-form").on("submit", function (e) {
        e.preventDefault();
        var input = $(this).find("input[type='email']");
        var email = (input.val() || "").trim().toLowerCase();
        if (!email) return;
        try {
            var db = JSON.parse(localStorage.getItem(STORAGE_KEY) || "null");
            if (db && Array.isArray(db.subscribers)) {
                var exists = db.subscribers.some(function (s) { return s.email === email; });
                if (!exists) {
                    db.subscribers.unshift({
                        id: "SUB-" + Date.now().toString().slice(-4),
                        email: email,
                        source: "Website Footer",
                        status: "active",
                        subscribedAt: new Date().toISOString().slice(0, 10)
                    });
                    localStorage.setItem(STORAGE_KEY, JSON.stringify(db));
                }
            }
        } catch (err) {}
        input.val("");
        showToast("Terima kasih! Email " + email + " berhasil berlangganan.");
    });

    $(".header-search-form").on("submit", function (e) {
        e.preventDefault();
        var q = ($(this).find("input[type='search']").val() || "").trim().toLowerCase();
        var menuEl = document.getElementById("menu");
        if (menuEl) menuEl.scrollIntoView({ behavior: "smooth" });
        $(".dish-box-wp").each(function () {
            var text = $(this).text().toLowerCase();
            if (!q || text.indexOf(q) !== -1) {
                $(this).show();
            } else {
                $(this).hide();
            }
        });
    });

    $(".scrolltop").on("click", function () {
        window.scrollTo({ top: 0, behavior: "smooth" });
    });
});


jQuery(window).on('load', function () {
    $('body').removeClass('body-fixed');

    //activating tab of filter
    let targets = document.querySelectorAll(".filter");
    let activeTab = 0;
    let animation;

    if (!targets.length) return;

    for (let i = 0; i < targets.length; i++) {
        targets[i].index = i;
        targets[i].addEventListener("click", moveBar);
    }

    // initial position on first === All 
    gsap.set(".filter-active", {
        x: targets[0].offsetLeft,
        width: targets[0].offsetWidth
    });

    function moveBar() {
        if (this.index != activeTab) {
            if (animation && animation.isActive()) {
                animation.progress(1);
            }
            animation = gsap.timeline({
                defaults: {
                    duration: 0.4
                }
            });
            let old = activeTab;
            activeTab = this.index;
            animation.to(".filter-active", {
                x: targets[activeTab].offsetLeft,
                width: targets[activeTab].offsetWidth
            });

            animation.to(targets[old], {
                color: "#0d0d25",
                ease: "none"
            }, 0);
            animation.to(targets[activeTab], {
                color: "#fff",
                ease: "none"
            }, 0);
        }
    }
});
