# Что делает: возвращает ВСЁ как было до правок — файлы программы из папки pure и настройки слотов Qwen4 из папки pure.
# Противоположность — батник «Изменения» (кладёт файлы из папки patched).
# Важно: после этого нужно полностью закрыть Страту и открыть заново.

$ErrorActionPreference = 'Stop'
$root = 'D:\Dream\Restore\Workspace\Scripts\qwen4-patch'
$src  = Join-Path $root 'pure'
$what = 'ЧИСТАЯ СТАРАТА (откат к исходным файлам)'

$ctlRoot = 'C:\Users\KAIRON\AppData\Local\Strata\components\control'
$inst    = 'C:\Users\KAIRON\AppData\Local\Strata\install'

# самая свежая папка оболочки Страта (её имя — номер версии)
$dirs = Get-ChildItem -LiteralPath $ctlRoot -Directory |
        Where-Object { $_.Name -match '^\d+(\.\d+)+$' -and
                       (Test-Path -LiteralPath (Join-Path $_.FullName 'strata_control\qwen4_family.py')) }
if (-not $dirs) { Write-Host 'Не нашёл папку оболочки Страта. Ничего не менял.'; exit 1 }
$ctl     = ($dirs | Sort-Object { [version]$_.Name } | Select-Object -Last 1).FullName
$ctlName = (Split-Path $ctl -Leaf)
$marker  = (Get-Content -LiteralPath (Join-Path $root 'version.txt') -Raw).Trim()

Write-Host ("=== " + $what + " ===")
Write-Host ("Папка оболочки: " + $ctlName)

$jobs = @(
  @{ src = 'qwen4_dialect.py';                     dst = (Join-Path $ctl 'serve\qwen4_dialect.py');                     kind = 'py' },
  @{ src = 'qwen4_family.py';                      dst = (Join-Path $ctl 'strata_control\qwen4_family.py');             kind = 'py' },
  @{ src = 'strata-qwen4-35b-a3b-ud-iq4_xs.json';  dst = (Join-Path $inst 'strata-qwen4-35b-a3b-ud-iq4_xs.json');       kind = 'json' },
  @{ src = 'strata-qwen4-35b-a3b-ud-iq3_xxs.json'; dst = (Join-Path $inst 'strata-qwen4-35b-a3b-ud-iq3_xxs.json');      kind = 'json' }
)

$stamp = Get-Date -Format 'yyyy-MM-dd.HH-mm-ss'
$bdir  = Join-Path $root ('backup\' + $stamp)
New-Item -ItemType Directory -Force -Path $bdir | Out-Null

$py = Join-Path $ctl 'python\python.exe'
if (-not (Test-Path -LiteralPath $py)) { $py = 'python' }

$skip = ($ctlName -ne $marker)
if ($skip) {
  Write-Host ('ВНИМАНИЕ: запасы снимались с версии ' + $marker + ', а сейчас стоит ' + $ctlName + '.')
  Write-Host  '        Файлы программы НЕ тронул (боюсь наложить старое на новое), настройки слотов поменял.'
}

foreach ($j in $jobs) {
  $from = Join-Path $src $j.src
  $to   = $j.dst
  if ($j.kind -eq 'py' -and $skip) { Write-Host ('ПРОПУСК (версия): ' + $j.src); continue }
  if (-not (Test-Path -LiteralPath $from)) { Write-Host ('Нет файла-источника: ' + $from); exit 1 }
  if (-not (Test-Path -LiteralPath $to))   { Write-Host ('Нет целевого файла: ' + $to); exit 1 }
  Copy-Item -LiteralPath $to -Destination (Join-Path $bdir ($j.src + '.было')) -Force
  Copy-Item -LiteralPath $from -Destination $to -Force
  (Get-Item -LiteralPath $to).LastWriteTime = Get-Date
  Write-Host ('положил: ' + $to)
  if ($j.kind -eq 'json') {
    $c = Get-Content -LiteralPath $to -Raw | ConvertFrom-Json
    Write-Host ('        читается, защита=' + $c.reasoning_loop_recovery + ' бюджет=' + $c.reasoning_budget_tokens + ' уровень=' + $c.effort + ' размышление=' + $c.thinking)
    Write-Host ('        хвост ключей движка: ' + (($c.args | Select-Object -Last 4) -join ' '))
  } else {
    & $py -m py_compile $to 2>&1 | ForEach-Object { if ("" + $_) { Write-Host ('        ' + $_) } }
    if ($LASTEXITCODE -eq 0) { Write-Host '        программа читает файл без ошибок' }
    else { Write-Host ('        ОШИБКА ЧТЕНИЯ, код ' + $LASTEXITCODE + ' — верни чистую версию батником') }
  }
}

Write-Host ('то, что было рядом, сохранено в: ' + $bdir)
Write-Host 'ИТОГ: версия без наших правок. Закрой Страту целиком и открой заново, потом заново загрузи модель.'