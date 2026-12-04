@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo.
echo  Publicando el relevo de Familink en Cloudflare (plan gratuito)...
echo  La primera vez se abre el navegador para entrar en tu cuenta de Cloudflare.
echo.
call npx --yes wrangler@4 deploy
echo.
echo  Copia la direccion que termina en .workers.dev: es la del relevo.
pause
