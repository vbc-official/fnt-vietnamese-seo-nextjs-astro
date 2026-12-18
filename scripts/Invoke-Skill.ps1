<#
.SYNOPSIS
PowerShell runner for standalone skill repository fnt-vietnamese-seo-nextjs-astro.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/fnt-vietnamese-seo-nextjs-astro'
)

$ErrorActionPreference = 'Stop'
$SkillId = '424'
$SkillSlug = 'fnt-vietnamese-seo-nextjs-astro'
$RepoUrl = 'https://github.com/vbc-official/fnt-vietnamese-seo-nextjs-astro.git'

$RequiredInputs = @(
    @{ Field = 'Framework sử dụng'; Detail = 'Next.js (App Router với Metadata API / ISR) hoặc Astro (SSG/SSR).' },
    @{ Field = 'Cấu trúc danh mục & ngôn ngữ'; Detail = 'Danh sách ngôn ngữ hỗ trợ (ví dụ `/vi/...` hoặc gốc `/` cho tiếng Việt, `/en/...` cho tiếng Anh).' },
    @{ Field = 'Loại trang cần tối ưu SEO'; Detail = 'Trang chủ, Trang danh mục (Filter/Pagination), Trang chi tiết sản phẩm, Trang bài viết blog.' },
    @{ Field = 'Quy tắc chuyển hướng URL cũ (301 Redirect)'; Detail = 'Xử lý khi đổi tên bài viết/sản phẩm làm thay đổi slug mà không mất thứ hạng SEO cũ.' }
)
$Checklist = @(
    'Hàm `toVietnameseSlug` kèm unit test cho các từ tiếng Việt đặc biệt (đ/Đ, dấu câu, khoảng trắng).',
    'Cấu hình Metadata API (Next.js) / SEO Layout (Astro) đầy đủ Canonical, hreflang, OpenGraph chuẩn Zalo/FB.',
    'Component JSON-LD cho Product, Article, BreadcrumbList đã kiểm tra qua Google Rich Results Test.',
    'Endpoint `sitemap.xml` động và `robots.txt` chuẩn xác.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Tối ưu SEO đa ngôn ngữ và cấu trúc URL chuẩn tiếng Việt trên Next.js / Astro'
            Category = 'Tích hợp Web/App & Fintech Việt Nam'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
