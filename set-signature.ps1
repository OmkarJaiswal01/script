# Final-Set-OutlookSignature-FINAL-fixed3.ps1

Set-StrictMode -Version Latest

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
 
function PromptIfEmpty([string]$prompt, [string]$default) {

    if ($default) {

        $r = Read-Host "$prompt [$default]"

        if ($r -eq "") { return $default } else { return $r }

    } else {

        return Read-Host $prompt

    }

}
 
$envName = $env:USERNAME

$defaultEmail = if ($envName) { "$envName@$env:USERDNSDOMAIN" } else { "" }
 
$DisplayName = PromptIfEmpty "Display name" $envName

$Title       = PromptIfEmpty "Job title (leave blank if none)" ""

$Mobile      = PromptIfEmpty "Mobile (leave blank if none)" ""

$Office      = PromptIfEmpty "Office phone (leave blank if none)" ""

$Email       = PromptIfEmpty "Email address" $defaultEmail

$Website     = PromptIfEmpty "Website (leave blank if none)" ""

$LogoUrl     = PromptIfEmpty "Logo image URL (leave blank if none)" ""
 
# Build optional logo HTML

if ([string]::IsNullOrEmpty($LogoUrl)) {

    $logoImg = ""

} else {

    $logoImg = "<img src='$LogoUrl' alt='Logo' style='height:60px; display:block;' />"

}
 
# Contact line

$contactParts = @()

if ($Mobile) { $contactParts += "M: $Mobile" }

if ($Office) { $contactParts += "O: $Office" }

if ($Email)  { $contactParts += "<a href='mailto:$Email' style='color:#1a73e8; text-decoration:none;'>$Email</a>" }

$contactLine = [string]::Join(" &nbsp;|&nbsp; ", $contactParts)
 
$webLine = ""

if ($Website) { $webLine = "<div style='margin-top:6px;'><a href='$Website' style='color:#1a73e8; text-decoration:none;'>$Website</a></div>" }
 
# Build signature body

$signatureBody = @"
<div style='font-family:Segoe UI, Arial, sans-serif; font-size:12px; color:#222;'>
<table cellpadding='0' cellspacing='0' style='border:none;'><tr>
<td valign='top' style='padding-right:12px;'>$logoImg</td>
<td valign='top' style='padding-top:4px;'>
<div style='font-weight:700; font-size:13px; color:#111;'>$DisplayName</div>
<div style='color:#555; margin-top:2px;'>$Title</div>
<div style='margin-top:6px; color:#333;'>$contactLine</div>

        $webLine
</td>
</tr></table>
</div>

"@
 
# Copy to clipboard

$fragmentStart = '<!--StartFragment-->'

$fragmentEnd   = '<!--EndFragment-->'

$html = "<html><body>`r`n$fragmentStart`r`n$signatureBody`r`n$fragmentEnd`r`n</body></html>"
 
try {

    Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop

    [System.Windows.Forms.Clipboard]::SetText($html, [System.Windows.Forms.TextDataFormat]::Html)

    Write-Host "✅ Signature HTML copied to clipboard (HTML format)."

} catch {

    Set-Clipboard -Value $html -AsPlainText

    Write-Host "⚠️ Copied as plain text (HTML paste may not work everywhere)."

}
 
$owaSigUrl = "https://outlook.office.com/mail/options/general/signatures"

Start-Process $owaSigUrl
 
Write-Host "`n➡️ Paste (Ctrl+V) into Outlook Web signature editor and Save.`nDone. ✅"

Outlook
 