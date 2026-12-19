@echo off
chcp 65001 >nul
cd /d "%~dp0"
rem A folder setup never ran in has no prices, statements or email yet;
rem refreshing prices alone would open a half-empty app, so install first.
if not exist ".env" goto :needsetup
if not exist "data\fastdeep_prices.csv" goto :needsetup
call "%~dp0_find_python.bat"
if errorlevel 1 pause & exit /b 1
echo กำลังดึงราคาล่าสุดจาก Yahoo Finance...
"%FASTDEEP_PYTHON%" -m fastdeep_scanner update-prices --universe data\fastdeep_universe.csv --out data\fastdeep_prices.csv --range 5y --interval 1d --pause 0.05 --min-success-ratio 0.97 --workers 6 --request-timeout 12
if errorlevel 1 (
  echo.
  echo ดึงราคาไม่สำเร็จ - ตรวจอินเทอร์เน็ต หรือรอสักครู่แล้วลองใหม่
  echo ถ้าค้างนาน ให้กด Ctrl+C แล้วรันไฟล์นี้อีกครั้ง
  pause
  exit /b 1
)
if not exist "data\fastdeep_hall_prices.csv" (
  echo กำลังดึงราคาย้อนหลัง 10 ปี สำหรับหน้า Hall of Fame...
  "%FASTDEEP_PYTHON%" -m fastdeep_scanner update-prices --universe data\fastdeep_universe.csv --out data\fastdeep_hall_prices.csv --range 10y --interval 1mo --pause 0.05 --min-success-ratio 0.90 --workers 6 --request-timeout 12 --deadline-seconds 900
)
echo.
echo กำลังเปิด FastDeep Scanner...
call "%~dp0OPEN_FASTDEEP_SCANNER.bat"
exit /b 0

:needsetup
echo.
echo   โฟลเดอร์นี้ยังไม่ได้ติดตั้ง - จะเริ่มติดตั้งให้ตอนนี้ (setup)
echo   ถ้าเคยติดตั้งไว้ที่โฟลเดอร์อื่น ปิดหน้าต่างนี้ แล้วเปิดไฟล์จากโฟลเดอร์เดิมแทน
echo.
call "%~dp0setup.bat"
