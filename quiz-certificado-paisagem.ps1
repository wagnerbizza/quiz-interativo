$ErrorActionPreference = 'Stop'
$caminho = Join-Path $PSScriptRoot 'app.js'
$bytes = [IO.File]::ReadAllBytes($caminho)
$bom = $bytes.Length -ge 3 -and $bytes[0] -eq 239 -and $bytes[1] -eq 187 -and $bytes[2] -eq 191
$encoding = [Text.UTF8Encoding]::new($bom, $true)
$original = [IO.File]::ReadAllText($caminho, $encoding)
$ajustes = @(
    @{ Antes = '@page{size:A4;margin:14mm}*{box-sizing:border-box}'; Depois = '@page{size:${tipo === "certificado" ? "A4 landscape" : "A4"};margin:14mm}*{box-sizing:border-box}' }
    @{ Antes = 'border:5px double #92400e;padding:35px;min-height:245mm;text-align:center'; Depois = 'border:5px double #92400e;padding:8mm 10mm;text-align:center;overflow-wrap:anywhere' }
    @{ Antes = 'font-size:30px;color:#92400e;margin-top:35px'; Depois = 'font-size:30px;color:#92400e;margin-top:3mm' }
    @{ Antes = 'font-size:15px;margin-top:35px'; Depois = 'font-size:15px;margin-top:5mm' }
    @{ Antes = 'font-size:15px;line-height:1.8;max-width:650px;margin:25px auto'; Depois = 'font-size:15px;line-height:1.5;max-width:230mm;margin:4mm auto' }
    @{ Antes = 'class="assinaturas" style="margin-top:100px"'; Depois = 'class="assinaturas" style="margin-top:12mm;break-inside:avoid"' }
)
if ($original.Contains($ajustes[0].Depois)) {
    Write-Host 'O certificado ja usa A4 em paisagem.'
    return
}
if (-not $original.Contains('window.gerarCertificadoPorId')) {
    throw 'Coloque este arquivo na pasta quiz-interativo, ao lado do app.js.'
}
$ajustado = $original
foreach ($ajuste in $ajustes) {
    if ([regex]::Matches($ajustado, [regex]::Escape($ajuste.Antes)).Count -ne 1) {
        throw "Trecho diferente da versao esperada. O app.js foi preservado: $($ajuste.Antes)"
    }
    $ajustado = $ajustado.Replace($ajuste.Antes, $ajuste.Depois)
}
[IO.File]::WriteAllText($caminho, $ajustado, $encoding)
Write-Host 'Certificado ajustado para A4 em paisagem.' -ForegroundColor Green

