#!/usr/bin/env node
"use strict";

const fs = require("fs");
const path = require("path");

const SKILL_SPEC = {
  "id": "424",
  "slug": "fnt-vietnamese-seo-nextjs-astro",
  "title": "Tối ưu SEO đa ngôn ngữ và cấu trúc URL chuẩn tiếng Việt trên Next.js / Astro",
  "description": "Thiết kế cấu trúc URL, slug tiếng Việt chuẩn không dấu, dữ liệu có cấu trúc JSON-LD (Schema.org), OpenGraph chia sẻ Zalo/Facebook, Sitemap động và SEO đa ngôn ngữ (hreflang) trên Next.js App Router hoặc Astro.",
  "category": "Tích hợp Web/App & Fintech Việt Nam",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Framework sử dụng",
      "detail": "Next.js (App Router với Metadata API / ISR) hoặc Astro (SSG/SSR)."
    },
    {
      "field": "Cấu trúc danh mục & ngôn ngữ",
      "detail": "Danh sách ngôn ngữ hỗ trợ (ví dụ `/vi/...` hoặc gốc `/` cho tiếng Việt, `/en/...` cho tiếng Anh)."
    },
    {
      "field": "Loại trang cần tối ưu SEO",
      "detail": "Trang chủ, Trang danh mục (Filter/Pagination), Trang chi tiết sản phẩm, Trang bài viết blog."
    },
    {
      "field": "Quy tắc chuyển hướng URL cũ (301 Redirect)",
      "detail": "Xử lý khi đổi tên bài viết/sản phẩm làm thay đổi slug mà không mất thứ hạng SEO cũ."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Xây dựng bộ tạo Slug tiếng Việt chuẩn SEO",
      "actions": [
        "Viết hàm `toVietnameseSlug(title)`: chuyển chữ thường, thay `đ/Đ` -> `d`, bỏ dấu Unicode NFD, thay mọi ký tự không phải `[a-z0-9]` bằng dấu `-`, gộp nhiều dấu `-` liên tiếp và cắt bỏ ở đầu/cuối.",
        "Khi tiêu đề sản phẩm thay đổi và sinh slug mới, lưu lại slug cũ vào bảng `url_redirects` để tự động trả về HTTP 301 Permanent Redirect sang slug mới."
      ]
    },
    {
      "stepTitle": "Cấu hình Canonical URL và phân trang chống trùng lặp",
      "actions": [
        "Thiết lập thẻ `<link rel=\"canonical\">` cho mọi trang; loại bỏ các query parameters rác như `?fbclid=`, `?zarsrc=`, `?utm_source=` khỏi URL canonical.",
        "Với trang danh mục có bộ lọc phức tạp, quy định rõ trang nào được `index, follow` và trang lọc tổ hợp nào đặt `noindex, follow` để tiết kiệm Crawl Budget."
      ]
    },
    {
      "stepTitle": "Triển khai Metadata OpenGraph tối ưu cho Zalo và Facebook",
      "actions": [
        "Xuất đầy đủ `og:title`, `og:description`, `og:url`, `og:type` và `og:image` dạng URL tuyệt đối (HTTPS), kích thước khuyến nghị 1200x630px, dung lượng < 300KB để Zalo/Facebook tải nhanh không bị mất ảnh preview.",
        "Đảm bảo Metadata được render ngay từ phía Server (SSR/SSG), không render bằng JavaScript phía Client."
      ]
    },
    {
      "stepTitle": "Nhúng dữ liệu có cấu trúc JSON-LD (Rich Snippets)",
      "actions": [
        "Tạo component sinh JSON-LD cho `Product` (hiển thị giá `priceCurrency: 'VND'`, `availability`, `aggregateRating`), `BreadcrumbList` và `Organization`.",
        "Escape ký tự `<` thành `\\u003c` khi nhúng JSON-LD vào thẻ `<script type=\"application/ld+json\">` để phòng chống XSS."
      ]
    },
    {
      "stepTitle": "Xuất Sitemap XML động, Robots.txt và Core Web Vitals",
      "actions": [
        "Tạo `sitemap.xml` (tự động tách thành `sitemap-index` nếu vượt quá 10.000 URL) và `robots.txt` chặn crawl các trang `/admin`, `/checkout`, `/api`, `/search`.",
        "Tối ưu ảnh bằng `next/image` hoặc `@astrojs/image` (WebP/AVIF, khai báo rõ width/height chống CLS) và preload font tiếng Việt tránh nhảy chữ."
      ]
    }
  ],
  "rules": [
    "Hàm slug chuẩn: `str.toLowerCase().replace(/[đĐ]/g, 'd').normalize('NFD').replace(/[\\u0300-\\u036f]/g, '').replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '')`.",
    "Giá tiền trong Schema.org Product cho Việt Nam: `priceCurrency: 'VND'`, `price` là chuỗi số nguyên không chứa dấu chấm/phẩy.",
    "Mỗi trang đa ngôn ngữ phải có đủ cặp thẻ `hreflang` trỏ qua lại lẫn nhau và thẻ `x-default`."
  ],
  "pitfalls": [
    "Dùng đường dẫn tương đối (`/images/og.jpg`) cho `og:image` hoặc ảnh nặng 3-5MB khiến khi gửi link qua Zalo không hiện ảnh thumbnail.",
    "Để Google index hàng loạt URL có chứa `?utm_source=`, `?fbclid=` hoặc `?sort=price_asc` vì thiếu thẻ Canonical chuẩn.",
    "Đổi slug bài viết nhưng không tạo 301 Redirect làm toàn bộ backlink cũ dẫn về trang lỗi 404."
  ],
  "checklist": [
    "Hàm `toVietnameseSlug` kèm unit test cho các từ tiếng Việt đặc biệt (đ/Đ, dấu câu, khoảng trắng).",
    "Cấu hình Metadata API (Next.js) / SEO Layout (Astro) đầy đủ Canonical, hreflang, OpenGraph chuẩn Zalo/FB.",
    "Component JSON-LD cho Product, Article, BreadcrumbList đã kiểm tra qua Google Rich Results Test.",
    "Endpoint `sitemap.xml` động và `robots.txt` chuẩn xác."
  ]
};

function buildTemplate() {
  const tpl = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    tpl[item.field] = "";
  }
  return tpl;
}

function validateInput(payload) {
  const present = [];
  const missing = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const val = payload[item.field];
    if (val === undefined || val === null || String(val).trim() === "") missing.push(item.field);
    else present.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const score = total > 0 ? Math.round((present.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missing.length === 0, readinessPercent: score, presentFields: present, missingFields: missing };
}

function main() {
  const args = process.argv.slice(2);
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const target = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(target, JSON.stringify(buildTemplate(), null, 2) + "\n", "utf8");
    console.log("Created template:", target);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const result = validateInput(JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")));
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  if (args.includes("--checklist")) {
    SKILL_SPEC.checklist.forEach((item, i) => console.log(`${i + 1}. [ ] ${item}`));
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    requiredFields: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (require.main === module) {
  main();
}

module.exports = { SKILL_SPEC, buildTemplate, validateInput };
