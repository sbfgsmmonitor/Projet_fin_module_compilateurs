@echo off
if "%1"=="" goto end0
\tc\turboasm\tasm /zi %1,%1,kiki
if errorlevel==1 goto end0
\tc\turboasm\tlink /v/l %1,%1
if errorlevel==1 goto end0
\turbod\td %1
:end0
echo fin


