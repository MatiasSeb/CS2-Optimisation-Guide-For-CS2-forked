@echo off
rem Doble clic para abrir el CS2 Tuning Kit (pide administrador).
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0CS2-Tuning-Kit.ps1" %*
