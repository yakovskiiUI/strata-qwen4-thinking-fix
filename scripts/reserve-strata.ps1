# Делает резерв того, что жалко потерять, если Страта перестанет запускаться или переустановка всё сотрёт.
# Ничего НЕ удаляет: только копирует в новую папку с датой. Противоположность не нужна - старая копия остаётся лежать.
# После резерва на экране пишется, что скопировано и совпало ли количество файлов с оригиналом.

$ErrorActionPreference = 'Stop'
$dstRoot = 'D:\Dream\Restore\reserv\strata'
$stamp   = Get-Date -Format 'yyyy-MM-dd'
$dst     = Join-Path $dstRoot $stamp
if (Test-Path -LiteralPath $dst) { $dst = Join-Path $dstRoot (Get-Date -Format 'yyyy-MM-dd.HH-mm') }
New-Item -ItemType Directory -Force -Path $dst | Out-Null

Write-Host ('=== РЕЗЕРВ СТРАТЫ -> ' + $dst + ' ===')

$pairs = @(
  @{ src = 'C:\Users\KAIRON\.strata\data';                                        dst = (Join-Path $dst 'strata-data');      what = 'чат, память агента, настройки экземпляров (самое важное)' },
  @{ src = 'C:\Users\KAIRON\AppData\Local\Strata\install';                        dst = (Join-Path $dst 'appdata-install');  what = 'настройки слотов и пути к файлам моделей' },
  @{ src = 'D:\Dream\Restore\Workspace\Scripts\qwen4-patch';                      dst = (Join-Path $dst 'qwen4-patch');      what = 'наши запасы: как было / как надо / что было перед заменами' },
  @{ src = 'D:\Dream\Restore\Workspace\Zadachi\strata-qwen4-thinking-fix';        dst = (Join-Path $dst 'repozitoriy');      what = 'репозиторий с правками и описанием (копия, без служебной папки гита)' }
)

foreach ($p in $pairs) {
  if (-not (Test-Path -LiteralPath $p.src)) { Write-Host ('НЕТ ИСТОЧНИКА, пропускаю: ' + $p.src); continue }
  $args2 = @($p.src, $p.dst, '/E', '/R:1', '/W:1', '/NFL', '/NDL', '/NJH', '/NJS', '/NP')
  if ($p.dst -like '*repozitoriy') { $args2 += @('/XD', (Join-Path $p.src '.git')) }
  & robocopy @args2 | Out-Null
  $code = $LASTEXITCODE
  $was  = @(Get-ChildItem -LiteralPath $p.src -Recurse -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\\.git\\' })
  $now  = @(Get-ChildItem -LiteralPath $p.dst -Recurse -File -Force -ErrorAction SilentlyContinue)
  $skip = $was.Count - $now.Count
  Write-Host ('скопировано: ' + $p.dst)
  Write-Host ('        ' + $p.what)
  Write-Host ('        файлов в оригинале ' + $was.Count + ', в резерве ' + $now.Count + $(if ($skip -gt 0) {' (не скопировано ' + $skip + ' шт - занято программой или служебное)'} else {''}) + ' | размер резерва ' + [Math]::Round((($now | Measure-Object -Property Length -Sum).Sum)/1MB,1) + ' МиБ | код robocopy ' + $code)
  if ($code -ge 8) { Write-Host '        ОШИБКА копирования - смотри журнал robocopy выше' }
}

$root2 = Join-Path $dst 'appdata-root'
New-Item -ItemType Directory -Force -Path $root2 | Out-Null
foreach ($f in 'app-settings.json','shell-prefs.json') {
  $from = Join-Path 'C:\Users\KAIRON\AppData\Local\Strata' $f
  if (Test-Path -LiteralPath $from) { Copy-Item -LiteralPath $from -Destination (Join-Path $root2 $f) -Force; Write-Host ('скопирован файл: ' + $f) } else { Write-Host ('нет файла: ' + $f) }
}

$note = @(
 ('Резерв Страты сделан ' + (Get-Date -Format 'dd.MM.yyyy HH:mm')), '',
 'strata-data     - чаты, память агента, настройки экземпляров: возвращать копированием обратно в C:\Users\KAIRON\.strata\data',
 'appdata-install - настройки слотов: обратно в C:\Users\KAIRON\AppData\Local\Strata\install',
 'appdata-root    - app-settings.json и shell-prefs.json: обратно в C:\Users\KAIRON\AppData\Local\Strata',
 'qwen4-patch     - наши запасы «как было» и «как надо»; оттуда же работают батники «Чистая Страта» и «Изменения»',
 'repozitoriy     - копия репозитория с правками и подробным описанием (без служебной папки гита)',
 '',
 'ВАЖНО: модели (D:\Dream\Restore\lmstudio) и сама программа (AppData\Local\Strata\components) сюда не копируются -',
 'модели на месте, а программа скачивается заново. Если Страта не запускается: сначала «Чистая Страта» (откат правок),',
 'потом переустановка; чаты при этом не теряются, потому что они в .strata, а не в папке программы.',
 ('Общий размер этого резерва: ' + [Math]::Round(((Get-ChildItem -LiteralPath $dst -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum)/1MB,1) + ' МиБ')
)
$enc2 = New-Object Text.UTF8Encoding($true)
[IO.File]::WriteAllText((Join-Path $dst 'ГДЕ_ЧТО_ЛЕЖИТ.txt'), ($note -join "`r`n"), $enc2)
Write-Host ('описание папки: ' + (Join-Path $dst 'ГДЕ_ЧТО_ЛЕЖИТ.txt'))
Write-Host 'ИТОГ: резерв готов. Ничего не удалялось.'