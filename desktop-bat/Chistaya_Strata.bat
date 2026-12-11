@echo off
title Chistaya Strata (otkat)

rem ============================================================================
rem  ЧИСТАЯ СТАРАТА - откат к исходной версии (БЕЗ наших правок)
rem ----------------------------------------------------------------------------
rem  Что делает:
rem    1) Берёт файлы программы и настройки слотов Qwen4 из папки
rem         D:\Dream\Restore\Workspace\Scripts\qwen4-patch\pure   (там лежит "как было" до правок 11.12.2026)
rem    2) Перед заменой сохраняет то, что стоит сейчас, в
rem         D:\Dream\Restore\Workspace\Scripts\qwen4-patch\backup\<дата-время>
rem    3) Кладёт чистые файлы на места:
rem         - программы:  components\control\<версия>\serve\qwen4_dialect.py
rem                         components\control\<версия>\strata_control\qwen4_family.py
rem         - настройки:  install\strata-qwen4-35b-a3b-ud-iq4_xs.json  ("Еретик")
rem                         install\strata-qwen4-35b-a3b-ud-iq3_xxs.json
rem    4) Проверяется: файлы программы читаются, настройки слотов читаются, показывает ключи
rem
rem  Когда нужно: если Qwen4 после правок ведёт себя хуже, вообще не запускается,
rem               или надо чисто запустить 3.8 без наших правок.
rem  После нажатия: полностью закрыть Страту и открыть заново, затем заново загрузить модель.
rem  Сломалось - этот батник вернёт всё как было; "Изменения.bat" вернёт правки обратно.
rem  Внутри батника только ссылка на скрипт (из-за кириллицы в путях и именах).
rem ============================================================================

powershell -NoProfile -ExecutionPolicy Bypass -File "D:\Dream\Restore\Workspace\Scripts\clean-strata.ps1"
pause