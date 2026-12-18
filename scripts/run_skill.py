#!/usr/bin/env python3
"""Python runner and input validator for fnt-vietnamese-seo-nextjs-astro."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
