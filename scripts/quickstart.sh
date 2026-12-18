#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="424"
SKILL_SLUG="fnt-vietnamese-seo-nextjs-astro"
REPO_URL="https://github.com/vbc-official/fnt-vietnamese-seo-nextjs-astro.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Framework sử dụng" "Next.js (App Router với Metadata API / ISR) hoặc Astro (SSG/SSR)."
  printf '  - %s: %s\n' "Cấu trúc danh mục & ngôn ngữ" "Danh sách ngôn ngữ hỗ trợ (ví dụ `/vi/...` hoặc gốc `/` cho tiếng Việt, `/en/...` cho tiếng Anh)."
  printf '  - %s: %s\n' "Loại trang cần tối ưu SEO" "Trang chủ, Trang danh mục (Filter/Pagination), Trang chi tiết sản phẩm, Trang bài viết blog."
  printf '  - %s: %s\n' "Quy tắc chuyển hướng URL cũ (301 Redirect)" "Xử lý khi đổi tên bài viết/sản phẩm làm thay đổi slug mà không mất thứ hạng SEO cũ."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Hàm `toVietnameseSlug` kèm unit test cho các từ tiếng Việt đặc biệt (đ/Đ, dấu câu, khoảng trắng)."
  printf '%s\n' "2. [ ] Cấu hình Metadata API (Next.js) / SEO Layout (Astro) đầy đủ Canonical, hreflang, OpenGraph chuẩn Zalo/FB."
  printf '%s\n' "3. [ ] Component JSON-LD cho Product, Article, BreadcrumbList đã kiểm tra qua Google Rich Results Test."
  printf '%s\n' "4. [ ] Endpoint `sitemap.xml` động và `robots.txt` chuẩn xác."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Xây dựng bộ tạo Slug tiếng Việt chuẩn SEO"
  printf '   - %s\n' "Viết hàm `toVietnameseSlug(title)`: chuyển chữ thường, thay `đ/Đ` -> `d`, bỏ dấu Unicode NFD, thay mọi ký tự không phải `[a-z0-9]` bằng dấu `-`, gộp nhiều dấu `-` liên tiếp và cắt bỏ ở đầu/cuối."
  printf '   - %s\n' "Khi tiêu đề sản phẩm thay đổi và sinh slug mới, lưu lại slug cũ vào bảng `url_redirects` để tự động trả về HTTP 301 Permanent Redirect sang slug mới."
  printf '%s\n' "2. Cấu hình Canonical URL và phân trang chống trùng lặp"
  printf '   - %s\n' "Thiết lập thẻ `<link rel='canonical'>` cho mọi trang; loại bỏ các query parameters rác như `?fbclid=`, `?zarsrc=`, `?utm_source=` khỏi URL canonical."
  printf '   - %s\n' "Với trang danh mục có bộ lọc phức tạp, quy định rõ trang nào được `index, follow` và trang lọc tổ hợp nào đặt `noindex, follow` để tiết kiệm Crawl Budget."
  printf '%s\n' "3. Triển khai Metadata OpenGraph tối ưu cho Zalo và Facebook"
  printf '   - %s\n' "Xuất đầy đủ `og:title`, `og:description`, `og:url`, `og:type` và `og:image` dạng URL tuyệt đối (HTTPS), kích thước khuyến nghị 1200x630px, dung lượng < 300KB để Zalo/Facebook tải nhanh không bị mất ảnh preview."
  printf '   - %s\n' "Đảm bảo Metadata được render ngay từ phía Server (SSR/SSG), không render bằng JavaScript phía Client."
  printf '%s\n' "4. Nhúng dữ liệu có cấu trúc JSON-LD (Rich Snippets)"
  printf '   - %s\n' "Tạo component sinh JSON-LD cho `Product` (hiển thị giá `priceCurrency: 'VND'`, `availability`, `aggregateRating`), `BreadcrumbList` và `Organization`."
  printf '   - %s\n' "Escape ký tự `<` thành `\u003c` khi nhúng JSON-LD vào thẻ `<script type='application/ld+json'>` để phòng chống XSS."
  printf '%s\n' "5. Xuất Sitemap XML động, Robots.txt và Core Web Vitals"
  printf '   - %s\n' "Tạo `sitemap.xml` (tự động tách thành `sitemap-index` nếu vượt quá 10.000 URL) và `robots.txt` chặn crawl các trang `/admin`, `/checkout`, `/api`, `/search`."
  printf '   - %s\n' "Tối ưu ảnh bằng `next/image` hoặc `@astrojs/image` (WebP/AVIF, khai báo rõ width/height chống CLS) và preload font tiếng Việt tránh nhảy chữ."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Hàm slug chuẩn: `str.toLowerCase().replace(/[đĐ]/g, 'd').normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '')`."
  printf '  * %s\n' "Giá tiền trong Schema.org Product cho Việt Nam: `priceCurrency: 'VND'`, `price` là chuỗi số nguyên không chứa dấu chấm/phẩy."
  printf '  * %s\n' "Mỗi trang đa ngôn ngữ phải có đủ cặp thẻ `hreflang` trỏ qua lại lẫn nhau và thẻ `x-default`."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
