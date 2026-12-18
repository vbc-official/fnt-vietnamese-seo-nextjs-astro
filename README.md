# Tối ưu SEO đa ngôn ngữ và cấu trúc URL chuẩn tiếng Việt trên Next.js / Astro

> **Nhóm chuyên môn:** Tích hợp Web/App & Fintech Việt Nam | **Kho độc lập:** `vbc-official/fnt-vietnamese-seo-nextjs-astro` | **Giấy phép:** MIT

Thiết kế cấu trúc URL, slug tiếng Việt chuẩn không dấu, dữ liệu có cấu trúc JSON-LD (Schema.org), OpenGraph chia sẻ Zalo/Facebook, Sitemap động và SEO đa ngôn ngữ (hreflang) trên Next.js App Router hoặc Astro.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Tối ưu SEO đa ngôn ngữ và cấu trúc URL chuẩn tiếng Việt trên Next.js / Astro** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Xây dựng website thương mại điện tử, trang tin tức hoặc landing page sản phẩm cần lên top Google tại Việt Nam và quốc tế.
- Cần xử lý đúng chuẩn chuyển đổi tiêu đề tiếng Việt có dấu thành slug URL (ví dụ 'Áo dài truyền thống' -> 'ao-dai-truyen-thong').
- Cần tối ưu hiển thị ảnh thumbnail, tiêu đề và mô tả khi dán link chia sẻ qua Zalo, Facebook Messenger và Telegram.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `fnt-vietnamese-seo-nextjs-astro` để thực hiện: Tối ưu SEO đa ngôn ngữ và cấu trúc URL chuẩn tiếng Việt trên Next.js / Astro."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Tối ưu SEO đa ngôn ngữ và cấu trúc URL chuẩn tiếng Việt trên Next.js / Astro."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Tối ưu SEO đa ngôn ngữ và cấu trúc URL chuẩn tiếng Việt trên Next.js / Astro."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Hướng dẫn SEO Starter Guide của Google: cấu trúc URL thân thiện, thẻ Canonical chống trùng lặp nội dung, `hreflang` cho đa ngôn ngữ (`vi-VN`, `en-US`, `x-default`).
- Đặc tả Schema.org JSON-LD cho Product (giá VND, tình trạng còn hàng), Article, BreadcrumbList và Organization/LocalBusiness.
- Quy chuẩn OpenGraph (`og:title`, `og:description`, `og:image` kích thước chuẩn 1200x630px) cho trình thu thập dữ liệu của Zalo và Facebook.

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Framework sử dụng** | Next.js (App Router với Metadata API / ISR) hoặc Astro (SSG/SSR). |
| **Cấu trúc danh mục & ngôn ngữ** | Danh sách ngôn ngữ hỗ trợ (ví dụ `/vi/...` hoặc gốc `/` cho tiếng Việt, `/en/...` cho tiếng Anh). |
| **Loại trang cần tối ưu SEO** | Trang chủ, Trang danh mục (Filter/Pagination), Trang chi tiết sản phẩm, Trang bài viết blog. |
| **Quy tắc chuyển hướng URL cũ (301 Redirect)** | Xử lý khi đổi tên bài viết/sản phẩm làm thay đổi slug mà không mất thứ hạng SEO cũ. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Framework sử dụng": "<Next.js (App Router với Metadata API / ISR) hoặc>",
  "Cấu trúc danh mục & ngôn ngữ": "<Danh sách ngôn ngữ hỗ trợ (ví dụ `/vi/...` hoặc >",
  "Loại trang cần tối ưu SEO": "<Trang chủ, Trang danh mục (Filter/Pagination), T>",
  "Quy tắc chuyển hướng URL cũ (301 Redirect)": "<Xử lý khi đổi tên bài viết/sản phẩm làm thay đổi>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Xây dựng bộ tạo Slug tiếng Việt chuẩn SEO
  - Viết hàm `toVietnameseSlug(title)`: chuyển chữ thường, thay `đ/Đ` -> `d`, bỏ dấu Unicode NFD, thay mọi ký tự không phải `[a-z0-9]` bằng dấu `-`, gộp nhiều dấu `-` liên tiếp và cắt bỏ ở đầu/cuối.
  - Khi tiêu đề sản phẩm thay đổi và sinh slug mới, lưu lại slug cũ vào bảng `url_redirects` để tự động trả về HTTP 301 Permanent Redirect sang slug mới.

### Bước 2: Cấu hình Canonical URL và phân trang chống trùng lặp
  - Thiết lập thẻ `<link rel="canonical">` cho mọi trang; loại bỏ các query parameters rác như `?fbclid=`, `?zarsrc=`, `?utm_source=` khỏi URL canonical.
  - Với trang danh mục có bộ lọc phức tạp, quy định rõ trang nào được `index, follow` và trang lọc tổ hợp nào đặt `noindex, follow` để tiết kiệm Crawl Budget.

### Bước 3: Triển khai Metadata OpenGraph tối ưu cho Zalo và Facebook
  - Xuất đầy đủ `og:title`, `og:description`, `og:url`, `og:type` và `og:image` dạng URL tuyệt đối (HTTPS), kích thước khuyến nghị 1200x630px, dung lượng < 300KB để Zalo/Facebook tải nhanh không bị mất ảnh preview.
  - Đảm bảo Metadata được render ngay từ phía Server (SSR/SSG), không render bằng JavaScript phía Client.

### Bước 4: Nhúng dữ liệu có cấu trúc JSON-LD (Rich Snippets)
  - Tạo component sinh JSON-LD cho `Product` (hiển thị giá `priceCurrency: 'VND'`, `availability`, `aggregateRating`), `BreadcrumbList` và `Organization`.
  - Escape ký tự `<` thành `\u003c` khi nhúng JSON-LD vào thẻ `<script type="application/ld+json">` để phòng chống XSS.

### Bước 5: Xuất Sitemap XML động, Robots.txt và Core Web Vitals
  - Tạo `sitemap.xml` (tự động tách thành `sitemap-index` nếu vượt quá 10.000 URL) và `robots.txt` chặn crawl các trang `/admin`, `/checkout`, `/api`, `/search`.
  - Tối ưu ảnh bằng `next/image` hoặc `@astrojs/image` (WebP/AVIF, khai báo rõ width/height chống CLS) và preload font tiếng Việt tránh nhảy chữ.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Hàm slug chuẩn: `str.toLowerCase().replace(/[đĐ]/g, 'd').normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '')`.
- Giá tiền trong Schema.org Product cho Việt Nam: `priceCurrency: 'VND'`, `price` là chuỗi số nguyên không chứa dấu chấm/phẩy.
- Mỗi trang đa ngôn ngữ phải có đủ cặp thẻ `hreflang` trỏ qua lại lẫn nhau và thẻ `x-default`.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Dùng đường dẫn tương đối (`/images/og.jpg`) cho `og:image` hoặc ảnh nặng 3-5MB khiến khi gửi link qua Zalo không hiện ảnh thumbnail.
- [!] Để Google index hàng loạt URL có chứa `?utm_source=`, `?fbclid=` hoặc `?sort=price_asc` vì thiếu thẻ Canonical chuẩn.
- [!] Đổi slug bài viết nhưng không tạo 301 Redirect làm toàn bộ backlink cũ dẫn về trang lỗi 404.

### Checklist đầu ra bắt buộc
- [ ] Hàm `toVietnameseSlug` kèm unit test cho các từ tiếng Việt đặc biệt (đ/Đ, dấu câu, khoảng trắng).
- [ ] Cấu hình Metadata API (Next.js) / SEO Layout (Astro) đầy đủ Canonical, hreflang, OpenGraph chuẩn Zalo/FB.
- [ ] Component JSON-LD cho Product, Article, BreadcrumbList đã kiểm tra qua Google Rich Results Test.
- [ ] Endpoint `sitemap.xml` động và `robots.txt` chuẩn xác.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/fnt-vietnamese-seo-nextjs-astro.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\fnt-vietnamese-seo-nextjs-astro` (Windows) hoặc `~/.gemini/config/plugins/fnt-vietnamese-seo-nextjs-astro` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/fnt-vietnamese-seo-nextjs-astro/` vào `.agents/skills/fnt-vietnamese-seo-nextjs-astro` hoặc `.claude/skills/fnt-vietnamese-seo-nextjs-astro`.

### Cấu trúc tệp trong Repository
```text
fnt-vietnamese-seo-nextjs-astro/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/fnt-vietnamese-seo-nextjs-astro/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
