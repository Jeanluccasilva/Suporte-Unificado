@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 1252 >nul

rem ================================================================
rem Suporte Unificado - Jean Lucca Machado da Silva
rem Versao 4.1.1 - Suporte remoto e presencial
rem ================================================================

rem Copia localmente antes de elevar, inclusive se aberto da rede.
fltmc >nul 2>&1
if not errorlevel 1 goto ADMIN_OK

set "LOCALDIR=%LOCALAPPDATA%\SuporteUnificado"
set "LOCALBAT=%LOCALDIR%\Suporte_Unificado_Local.bat"
if not exist "%LOCALDIR%" mkdir "%LOCALDIR%" >nul 2>&1
if /i "%~f0"=="%LOCALBAT%" goto ELEVAR
copy /y "%~f0" "%LOCALBAT%" >nul 2>&1
if errorlevel 1 (
  echo Nao foi possivel criar a copia local:
  echo "%LOCALBAT%"
  pause
  exit /b 1
)

:ELEVAR
set "SU_LOCAL=%LOCALBAT%"
powershell.exe -NoLogo -NoProfile -Command "$q=[string][char]34; try{Start-Process cmd.exe -Verb RunAs -ArgumentList ('/d /c '+$q+$q+$env:SU_LOCAL+$q+$q) -ErrorAction Stop}catch{exit 1}"
if errorlevel 1 (
  echo Elevacao cancelada ou bloqueada.
  pause
  exit /b 2
)
exit /b 0

:ADMIN_OK
color 0B
set "APP=Suporte Unificado"
set "VER=4.1.1"
set "SU_SELF=%~f0"
set "ROOT=%ProgramData%\SuporteUnificado"
set "REPORTS=%ROOT%\Relatorios"
if not exist "%ROOT%" mkdir "%ROOT%" >nul 2>&1
if not exist "%REPORTS%" mkdir "%REPORTS%" >nul 2>&1
for /f %%I in ('powershell.exe -NoLogo -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "TS=%%I"
set "LOG=%ROOT%\SU_%COMPUTERNAME%_%TS%.log"
>"%LOG%" echo ===== %APP% v%VER% =====
title %APP% v%VER% - Administrador

:MODO
cls
call :HEADER "TIPO DE ATENDIMENTO"
echo 0 - Sair
echo 1 - Suporte remoto
echo 2 - Suporte presencial
echo ================================================================
call :LER
if "%OP%"=="0" goto FIM
if "%OP%"=="1" call :PS REMOTO & goto MODO
if "%OP%"=="2" goto PRESENCIAL
call :INVALIDA
goto MODO

:PRESENCIAL
call :DIAGNOSTICO

:MENU
cls
call :HEADER "SUPORTE PRESENCIAL"
echo Computador: %COMPUTERNAME%
echo Sugestoes : %SUG_RESUMO%
echo ================================================================
echo 0 - Voltar
echo 1 - Sugestoes e diagnostico preventivo
echo 2 - Informacoes da maquina
echo 3 - Rede e conectividade
echo 4 - Temporarios e manutencao
echo 5 - Energia e planos
echo 6 - Drivers e dispositivos
echo 7 - Processos, servicos e eventos
echo 8 - Utilitarios do Windows
echo 9 - Gerar pacote para chamado
echo R - Atualizar diagnostico
echo ================================================================
call :LER
if /i "%OP%"=="R" call :DIAGNOSTICO & goto MENU
if "%OP%"=="0" goto MODO
if "%OP%"=="1" call :PS SUGESTOES & call :LER_RESUMO & goto MENU
if "%OP%"=="2" goto INFO
if "%OP%"=="3" goto REDE
if "%OP%"=="4" goto MANUT
if "%OP%"=="5" goto ENERGIA
if "%OP%"=="6" goto DRIVERS
if "%OP%"=="7" goto MONITOR
if "%OP%"=="8" goto UTIL
if "%OP%"=="9" goto RELATORIO
call :INVALIDA
goto MENU

:INFO
cls
call :HEADER "INFORMACOES DA MAQUINA"
echo 0 - Voltar
echo 1 - Resumo completo
echo 2 - Hardware e memoria
echo 3 - Discos e espaco livre
echo 4 - Windows, BIOS, serial e UUID
echo 5 - Systeminfo
echo 6 - BitLocker, TPM e Secure Boot
echo ================================================================
call :LER
if "%OP%"=="0" goto MENU
if "%OP%"=="1" call :PS RESUMO & call :PAUSA & goto INFO
if "%OP%"=="2" goto HARDWARE
if "%OP%"=="3" goto DISCOS
if "%OP%"=="4" goto WINDOWS
if "%OP%"=="5" systeminfo & call :PAUSA & goto INFO
if "%OP%"=="6" call :PS SEGURANCA & call :PAUSA & goto INFO
call :INVALIDA
goto INFO

:HARDWARE
powershell.exe -NoLogo -NoProfile -Command "Get-CimInstance Win32_Processor|Format-List Name,NumberOfCores,NumberOfLogicalProcessors;Get-CimInstance Win32_PhysicalMemory|Select BankLabel,@{N='GB';E={[math]::Round($_.Capacity/1GB,2)}},Speed,Manufacturer,PartNumber|Format-Table -AutoSize"
call :PAUSA
goto INFO

:DISCOS
powershell.exe -NoLogo -NoProfile -Command "Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3'|Select DeviceID,VolumeName,FileSystem,@{N='TamanhoGB';E={[math]::Round($_.Size/1GB,2)}},@{N='LivreGB';E={[math]::Round($_.FreeSpace/1GB,2)}},@{N='LivrePct';E={if($_.Size){[math]::Round(100*$_.FreeSpace/$_.Size,1)}else{'Bloqueado'}}}|Format-Table -AutoSize"
call :PAUSA
goto INFO

:WINDOWS
powershell.exe -NoLogo -NoProfile -Command "$o=Get-CimInstance Win32_OperatingSystem;$b=Get-CimInstance Win32_BIOS;$p=Get-CimInstance Win32_ComputerSystemProduct;[pscustomobject]@{Windows=$o.Caption;Versao=$o.Version;Build=$o.BuildNumber;BIOS=$b.SMBIOSBIOSVersion;Serial=$b.SerialNumber;UUID=$p.UUID}|Format-List"
call :PAUSA
goto INFO

:REDE
cls
call :HEADER "REDE E CONECTIVIDADE"
echo 0 - Voltar
echo 1 - Ipconfig completo
echo 2 - Adaptadores, IP, gateway e DNS
echo 3 - Flush DNS
echo 4 - Testar internet e DNS
echo 5 - Ping personalizado
echo 6 - Testar porta TCP
echo 7 - Rotas, ARP e portas
echo 8 - Reset Winsock e TCP/IP
echo ================================================================
call :LER
if "%OP%"=="0" goto MENU
if "%OP%"=="1" ipconfig /all & call :PAUSA & goto REDE
if "%OP%"=="2" call :PS REDE & call :PAUSA & goto REDE
if "%OP%"=="3" ipconfig /flushdns & call :PAUSA & goto REDE
if "%OP%"=="4" call :PS CONECTIVIDADE & call :PAUSA & goto REDE
if "%OP%"=="5" goto PING
if "%OP%"=="6" goto PORTA
if "%OP%"=="7" route print & arp -a & netstat -ano & call :PAUSA & goto REDE
if "%OP%"=="8" goto RESET_REDE
call :INVALIDA
goto REDE

:PING
set "ALVO="
set /p "ALVO=Host ou IP: "
if not defined ALVO goto REDE
set "ALVO=%ALVO:"=%"
ping -n 5 "%ALVO%"
call :PAUSA
goto REDE

:PORTA
set "ALVO=" & set "PORTA="
set /p "ALVO=Host ou IP: "
set /p "PORTA=Porta TCP: "
if not defined ALVO goto REDE
if not defined PORTA goto REDE
powershell.exe -NoLogo -NoProfile -Command "$n=0;if([int]::TryParse($env:PORTA,[ref]$n) -and $n -ge 1 -and $n -le 65535){Test-NetConnection $env:ALVO -Port $n|Format-List ComputerName,RemoteAddress,RemotePort,TcpTestSucceeded}else{'Porta invalida.'}"
call :PAUSA
goto REDE

:RESET_REDE
echo ATENCAO: apaga IP fixo, gateway e DNS configurados manualmente.
call :CONFIRMA "Executar reset de rede?" || goto REDE
call :CRIAR_PASTA
ipconfig /all >"%OUT%\IPConfig_antes_reset.txt" 2>&1
echo Configuracao atual salva em: "%OUT%"
netsh winsock reset
netsh int ip reset
call :CONFIRMA "Reiniciar em 15 segundos?" && shutdown /r /t 15
call :PAUSA
goto REDE

:MANUT
if not defined UTEMP call :PERFIL
cls
call :HEADER "TEMPORARIOS E MANUTENCAO"
echo 0 - Voltar
echo 1 - Abrir TEMP do usuario
echo 2 - Abrir Windows Temp
echo 3 - Abrir Prefetch para inspecao
echo 4 - Abrir cache do Explorer
echo 5 - Abrir cache do Windows Update
echo 6 - Abrir todas as pastas
echo 7 - Limpar TEMP do usuario (mais de 24h)
echo 8 - Limpeza de Disco
echo 9 - DISM CheckHealth
echo 10 - DISM ScanHealth
echo 11 - DISM RestoreHealth
echo 12 - SFC Scannow
echo 13 - CHKDSK C: /scan
echo ================================================================
call :LER
if "%OP%"=="0" goto MENU
if "%OP%"=="1" start "" "%UTEMP%" & goto MANUT
if "%OP%"=="2" start "" "%SystemRoot%\Temp" & goto MANUT
if "%OP%"=="3" start "" "%SystemRoot%\Prefetch" & goto MANUT
if "%OP%"=="4" start "" "%ULOCAL%\Microsoft\Windows\Explorer" & goto MANUT
if "%OP%"=="5" start "" "%SystemRoot%\SoftwareDistribution\Download" & goto MANUT
if "%OP%"=="6" goto ABRIR_TEMP
if "%OP%"=="7" goto LIMPAR_TEMP
if "%OP%"=="8" start "" cleanmgr.exe & goto MANUT
if "%OP%"=="9" dism /Online /Cleanup-Image /CheckHealth & call :PAUSA & goto MANUT
if "%OP%"=="10" dism /Online /Cleanup-Image /ScanHealth & call :PAUSA & goto MANUT
if "%OP%"=="11" dism /Online /Cleanup-Image /RestoreHealth & call :PAUSA & goto MANUT
if "%OP%"=="12" sfc /scannow & call :PAUSA & goto MANUT
if "%OP%"=="13" chkdsk C: /scan & call :PAUSA & goto MANUT
call :INVALIDA
goto MANUT

:ABRIR_TEMP
start "" "%UTEMP%"
start "" "%SystemRoot%\Temp"
start "" "%SystemRoot%\Prefetch"
start "" "%ULOCAL%\Microsoft\Windows\Explorer"
start "" "%SystemRoot%\SoftwareDistribution\Download"
goto MANUT

:LIMPAR_TEMP
echo Pasta: "%UTEMP%"
call :CONFIRMA "Excluir temporarios do usuario?" || goto MANUT
call :PS LIMPAR_TEMP
call :PAUSA
call :DIAGNOSTICO
goto MANUT

:ENERGIA
cls
call :HEADER "ENERGIA E PLANOS"
powercfg /getactivescheme
echo ================================================================
echo 0 - Voltar
echo 1 - Listar planos
echo 2 - Ativar Equilibrado
echo 3 - Ativar Alto Desempenho
echo 4 - Ativar Desempenho Maximo
echo 5 - Configuracoes de energia
echo 6 - Relatorio de bateria
echo 7 - Relatorio de eficiencia
echo ================================================================
call :LER
if "%OP%"=="0" goto MENU
if "%OP%"=="1" powercfg /list & call :PAUSA & goto ENERGIA
if "%OP%"=="2" powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e & call :PAUSA & goto ENERGIA
if "%OP%"=="3" powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c & call :PAUSA & goto ENERGIA
if "%OP%"=="4" goto DESEMPENHO
if "%OP%"=="5" start "" ms-settings:powersleep & goto ENERGIA
if "%OP%"=="6" goto BATERIA
if "%OP%"=="7" goto EFICIENCIA
call :INVALIDA
goto ENERGIA

:DESEMPENHO
rem GUID fixo para nao duplicar o plano a cada uso
set "PLANO=5a1e0c4d-7b52-4f0e-9d3a-5e0f1c2b3a4d"
powercfg /query %PLANO% >nul 2>&1
if errorlevel 1 powercfg /duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 %PLANO%
powercfg /setactive %PLANO%
if errorlevel 1 echo Plano nao disponivel neste computador.
call :PAUSA
goto ENERGIA

:BATERIA
call :CRIAR_PASTA
powercfg /batteryreport /output "%OUT%\BatteryReport.html"
if exist "%OUT%\BatteryReport.html" start "" "%OUT%\BatteryReport.html"
call :PAUSA
goto ENERGIA

:EFICIENCIA
call :CRIAR_PASTA
powercfg /energy /duration 30 /output "%OUT%\EnergyReport.html"
if exist "%OUT%\EnergyReport.html" start "" "%OUT%\EnergyReport.html"
call :PAUSA
goto ENERGIA

:DRIVERS
cls
call :HEADER "DRIVERS E DISPOSITIVOS"
echo 0 - Voltar
echo 1 - Dispositivos com erro
echo 2 - Dispositivos desconhecidos
echo 3 - Drivers assinados
echo 4 - Drivers mais recentes
echo 5 - Gerenciador de Dispositivos
echo 6 - Atualizacoes opcionais
echo 7 - Verificar hardware
echo 8 - Exportar lista de drivers
echo ================================================================
call :LER
if "%OP%"=="0" goto MENU
if "%OP%"=="1" goto DRIVER_ERROS
if "%OP%"=="2" goto DRIVER_DESCONHECIDOS
if "%OP%"=="3" goto DRIVER_ASSINADOS
if "%OP%"=="4" goto DRIVER_RECENTES
if "%OP%"=="5" start "" devmgmt.msc & goto DRIVERS
if "%OP%"=="6" start "" ms-settings:windowsupdate-optionalupdates & goto DRIVERS
if "%OP%"=="7" pnputil /scan-devices & call :PAUSA & goto DRIVERS
if "%OP%"=="8" goto DRIVER_EXPORTAR
call :INVALIDA
goto DRIVERS

:DRIVER_ERROS
rem 22 = desativado manualmente, 45 = desconectado
powershell.exe -NoLogo -NoProfile -Command "$x=Get-CimInstance Win32_PnPEntity|Where-Object{$_.ConfigManagerErrorCode -and $_.ConfigManagerErrorCode -notin 22,45};if($x){$x|Select Name,PNPClass,ConfigManagerErrorCode,DeviceID|Format-Table -Wrap}else{'Nenhum dispositivo com erro.'}"
call :PAUSA
goto DRIVERS

:DRIVER_DESCONHECIDOS
powershell.exe -NoLogo -NoProfile -Command "$x=Get-CimInstance Win32_PnPEntity|Where-Object{$_.ConfigManagerErrorCode -eq 28 -or $_.Name -match 'Unknown|Desconhecido'};if($x){$x|Select Name,PNPClass,ConfigManagerErrorCode,DeviceID|Format-Table -Wrap}else{'Nenhum dispositivo desconhecido.'}"
call :PAUSA
goto DRIVERS

:DRIVER_ASSINADOS
powershell.exe -NoLogo -NoProfile -Command "Get-CimInstance Win32_PnPSignedDriver|Select DeviceName,DriverVersion,DriverDate,Manufacturer,IsSigned|Format-Table -AutoSize"
call :PAUSA
goto DRIVERS

:DRIVER_RECENTES
powershell.exe -NoLogo -NoProfile -Command "Get-CimInstance Win32_PnPSignedDriver|Sort DriverDate -Descending|Select -First 30 DeviceName,DriverVersion,DriverDate,Manufacturer|Format-Table -AutoSize"
call :PAUSA
goto DRIVERS

:DRIVER_EXPORTAR
call :CRIAR_PASTA
driverquery /v /fo csv >"%OUT%\Drivers.csv" 2>&1
echo Salvo em: "%OUT%"
call :PAUSA
goto DRIVERS

:MONITOR
cls
call :HEADER "PROCESSOS, SERVICOS E EVENTOS"
echo 0 - Voltar
echo 1 - Processos por CPU
echo 2 - Processos por RAM
echo 3 - Servicos automaticos parados (todos)
echo 4 - Eventos do sistema nas ultimas 24 horas
echo ================================================================
call :LER
if "%OP%"=="0" goto MENU
if "%OP%"=="1" goto CPU
if "%OP%"=="2" goto RAM
if "%OP%"=="3" goto SERVICOS
if "%OP%"=="4" goto EVENTOS
call :INVALIDA
goto MONITOR

:CPU
powershell.exe -NoLogo -NoProfile -Command "Get-Process|Sort CPU -Descending|Select -First 15 Name,Id,CPU,@{N='RAM_MB';E={[math]::Round($_.WorkingSet64/1MB,2)}}|Format-Table -AutoSize"
call :PAUSA
goto MONITOR

:RAM
powershell.exe -NoLogo -NoProfile -Command "Get-Process|Sort WorkingSet64 -Descending|Select -First 15 Name,Id,@{N='RAM_MB';E={[math]::Round($_.WorkingSet64/1MB,2)}}|Format-Table -AutoSize"
call :PAUSA
goto MONITOR

:SERVICOS
echo ExitCode 0 ou 1077 = parada normal.
powershell.exe -NoLogo -NoProfile -Command "$x=Get-CimInstance Win32_Service|Where-Object{$_.StartMode -eq 'Auto' -and $_.State -ne 'Running'};if($x){$x|Select Name,DisplayName,State,ExitCode|Format-Table -AutoSize}else{'Nenhum servico automatico parado.'}"
call :PAUSA
goto MONITOR

:EVENTOS
powershell.exe -NoLogo -NoProfile -Command "$d=(Get-Date).AddHours(-24);Get-WinEvent -FilterHashtable @{LogName='System';StartTime=$d;Level=1,2,3} -MaxEvents 100 -ErrorAction SilentlyContinue|Select TimeCreated,Id,ProviderName,LevelDisplayName,Message|Format-Table -Wrap"
call :PAUSA
goto MONITOR

:UTIL
cls
call :HEADER "UTILITARIOS"
echo 0 - Voltar
echo 1 - Gerenciador de Tarefas
echo 2 - MSInfo32
echo 3 - Gerenciamento do Computador
echo 4 - Visualizador de Eventos
echo 5 - Gerenciador de Dispositivos
echo 6 - Windows Update
echo 7 - GPUpdate Force
echo ================================================================
call :LER
if "%OP%"=="0" goto MENU
if "%OP%"=="1" start "" taskmgr & goto UTIL
if "%OP%"=="2" start "" msinfo32 & goto UTIL
if "%OP%"=="3" start "" compmgmt.msc & goto UTIL
if "%OP%"=="4" start "" eventvwr.msc & goto UTIL
if "%OP%"=="5" start "" devmgmt.msc & goto UTIL
if "%OP%"=="6" start "" ms-settings:windowsupdate & goto UTIL
if "%OP%"=="7" gpupdate /force & call :PAUSA & goto UTIL
call :INVALIDA
goto UTIL

:RELATORIO
call :CRIAR_PASTA
systeminfo >"%OUT%\SystemInfo.txt" 2>&1
ipconfig /all >"%OUT%\IPConfig.txt" 2>&1
route print >"%OUT%\Rotas.txt" 2>&1
netstat -ano >"%OUT%\Netstat.txt" 2>&1
driverquery /v /fo csv >"%OUT%\Drivers.csv" 2>&1
call :PS DIAG_TEXTO >"%OUT%\Diagnostico.txt" 2>&1
call :PS SEGURANCA >"%OUT%\BitLocker_TPM.txt" 2>&1
copy /y "%LOG%" "%OUT%\Execucao.log" >nul 2>&1
powershell.exe -NoLogo -NoProfile -Command "Compress-Archive -Path ($env:OUT+'\*') -DestinationPath ($env:OUT+'.zip') -Force"
if exist "%OUT%.zip" (echo Pacote: "%OUT%.zip") else (echo Falha ao compactar. Arquivos em: "%OUT%")
call :PAUSA
goto MENU

:DIAGNOSTICO
echo Executando diagnostico, aguarde...
del /q "%ROOT%\diagnostico.txt" >nul 2>&1
call :PS DIAG

:LER_RESUMO
set "SUG_RESUMO=Diagnostico nao concluido. Use R para repetir."
if exist "%ROOT%\diagnostico.txt" set /p "SUG_RESUMO=" <"%ROOT%\diagnostico.txt"
exit /b 0

:PERFIL
rem Pega o perfil de quem esta logado, mesmo elevando com outra conta
set "ULOCAL=%LOCALAPPDATA%"
del /q "%ROOT%\perfil.txt" >nul 2>&1
call :PS PERFIL
if exist "%ROOT%\perfil.txt" set /p "ULOCAL=" <"%ROOT%\perfil.txt"
set "UTEMP=%ULOCAL%\Temp"
exit /b 0

:PS
rem Roda a parte em PowerShell que fica no final deste arquivo
set "SU_ACAO=%~1"
powershell.exe -NoLogo -NoProfile -Command "$t=[IO.File]::ReadAllText($env:SU_SELF);. ([scriptblock]::Create($t.Substring($t.LastIndexOf('#::POWERSHELL::'))))"
exit /b %errorlevel%

:CRIAR_PASTA
for /f %%I in ('powershell.exe -NoLogo -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "RTS=%%I"
set "OUT=%REPORTS%\SU_%COMPUTERNAME%_%RTS%"
mkdir "%OUT%" >nul 2>&1
exit /b 0

:HEADER
echo ================================================================
echo   %APP% v%VER% - %~1
echo ================================================================
exit /b 0

:LER
set "OP="
set /p "OP=Escolha: "
if defined OP set "OP=%OP:"=%"
exit /b 0

:CONFIRMA
choice /C SN /N /M "%~1 [S/N]: "
if errorlevel 2 exit /b 1
if errorlevel 1 exit /b 0
exit /b 1

:INVALIDA
echo Opcao invalida.
timeout /t 2 >nul
exit /b 0

:PAUSA
echo.
pause
exit /b 0

:FIM
endlocal
exit /b 0

#::POWERSHELL::
$ErrorActionPreference = 'Continue'
$Raiz = Join-Path $env:ProgramData 'SuporteUnificado'
$Alvos = @()
$Cred = $null
$Ultimo = $null

function Titulo($txt) {
    Write-Host ('=' * 64)
    Write-Host "  $txt"
    Write-Host ('=' * 64)
}

function Pausa { [void](Read-Host "`nEnter para continuar") }

function Registrar($txt) {
    if ($env:LOG) {
        "$(Get-Date -Format 'dd/MM/yyyy HH:mm:ss') $env:USERNAME - $txt" |
            Out-File $env:LOG -Append -Encoding Default -ErrorAction SilentlyContinue
    }
}

function Mostrar($dados, [switch]$Lista) {
    $dados = @($dados | Where-Object { $_ })
    if (-not $dados.Count) { Write-Host 'Nada encontrado.'; return }
    $script:Ultimo = $dados
    if ($Lista) { $dados | Format-List | Out-Host }
    else { $dados | Format-Table -AutoSize -Wrap | Out-Host }
}

# ---------------- Diagnostico (usado no presencial e no remoto) ----------------

$Diag = {
    function Item($cod, $nome, $status, $det, $sug) {
        [pscustomobject]@{ Codigo = $cod; Item = $nome; Status = $status; Detalhe = $det; Sugestao = $sug }
    }
    $so = $null
    $ligado = $null
    try {
        $so = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $ligado = (Get-Date) - $so.LastBootUpTime
    } catch { }

    # Disco do sistema
    try {
        $d = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$env:SystemDrive'" -ErrorAction Stop
        if (-not $d.Size) { throw 'tamanho do disco nao informado' }
        $livre = [math]::Round($d.FreeSpace / 1GB, 1)
        $pct = [math]::Round(100 * $d.FreeSpace / $d.Size)
        $det = "$livre GB livres ($pct%)"
        if ($livre -lt 10 -or ($pct -lt 15 -and $livre -lt 40)) {
            Item 'DISCO' 'Disco' 'ATENCAO' $det 'Limpar temporarios e rodar a Limpeza de Disco.'
        } else { Item 'DISCO' 'Disco' 'OK' $det '' }
    } catch { Item 'DISCO' 'Disco' 'NAO VERIFICADO' "$_" '' }

    # Saude do disco fisico
    try {
        $f = @(Get-PhysicalDisk -ErrorAction Stop)
        $ruim = @($f | Where-Object { "$($_.HealthStatus)" -in 'Warning', 'Unhealthy' })
        if ($ruim.Count) {
            $det = ($ruim | ForEach-Object { "$($_.FriendlyName): $($_.HealthStatus)" }) -join '; '
            Item 'SAUDE' 'Saude disco' 'ATENCAO' $det 'Fazer backup e avaliar a troca do disco.'
        } else { Item 'SAUDE' 'Saude disco' 'OK' 'Sem falha informada' '' }
    } catch { Item 'SAUDE' 'Saude disco' 'NAO VERIFICADO' "$_" '' }

    # RAM: media de 3 leituras para nao pegar um pico
    try {
        $soma = 0
        foreach ($n in 1..3) {
            $m = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
            $soma += 100 * (1 - $m.FreePhysicalMemory / $m.TotalVisibleMemorySize)
            if ($n -lt 3) { Start-Sleep -Seconds 1 }
        }
        $uso = [math]::Round($soma / 3)
        $total = [math]::Round($m.TotalVisibleMemorySize / 1MB)
        $det = "$uso% de $total GB em uso"
        if ($uso -ge 85) {
            $top = (Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 3 | ForEach-Object { $_.Name }) -join ', '
            $sug = 'Fechar programas pesados.'
            if ($total -le 8) { $sug += ' Se for recorrente, avaliar 16 GB.' }
            Item 'RAM' 'Memoria' 'ATENCAO' "$det. Maiores: $top" $sug
        } else { Item 'RAM' 'Memoria' 'OK' $det '' }
    } catch { Item 'RAM' 'Memoria' 'NAO VERIFICADO' "$_" '' }

    # Drivers: 22 = desativado manualmente, 45 = desconectado
    try {
        $x = @(Get-CimInstance Win32_PnPEntity -ErrorAction Stop |
            Where-Object { $_.ConfigManagerErrorCode -and $_.ConfigManagerErrorCode -notin 22, 45 })
        if ($x.Count) {
            $det = ($x | Select-Object -First 5 | ForEach-Object {
                $nome = $_.Name
                if (-not $nome) { $nome = $_.DeviceID }
                "$nome (cod. $($_.ConfigManagerErrorCode))"
            }) -join '; '
            Item 'DRIVER' 'Drivers' 'ATENCAO' "$($x.Count) com erro: $det" 'Atualizar ou reinstalar o driver.'
        } else { Item 'DRIVER' 'Drivers' 'OK' 'Nenhum dispositivo com erro' '' }
    } catch { Item 'DRIVER' 'Drivers' 'NAO VERIFICADO' "$_" '' }

    # Reinicio pendente
    $pend = @()
    if (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired') { $pend += 'Windows Update' }
    if (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending') { $pend += 'componentes do Windows' }
    if ($pend.Count) {
        Item 'REINICIO' 'Reinicio' 'ATENCAO' "Pendente: $($pend -join ', ')" 'Reiniciar o computador.'
    } elseif ($ligado -and $ligado.TotalDays -ge 15) {
        Item 'REINICIO' 'Reinicio' 'ATENCAO' "Ligado ha $([int]$ligado.TotalDays) dias" 'Reiniciar o computador.'
    } else { Item 'REINICIO' 'Reinicio' 'OK' 'Nenhum pendente' '' }

    # Servicos: servico automatico parado nem sempre e erro. So conta quem parou
    # com codigo de falha ou os essenciais, que deveriam estar sempre rodando.
    try {
        if ($ligado -and $ligado.TotalMinutes -lt 5) { throw 'computador acabou de ligar, repita em alguns minutos' }
        $essenciais = 'Spooler', 'Dhcp', 'Dnscache', 'LanmanWorkstation', 'LanmanServer', 'EventLog', 'Winmgmt', 'Schedule', 'BFE', 'mpssvc', 'Netlogon'
        $ignorar = '^(gupdate|edgeupdate|GoogleUpdater|sppsvc|MapsBroker|RemoteRegistry|clr_optimization)'
        $x = @(Get-CimInstance Win32_Service -Filter "StartMode='Auto' AND State='Stopped'" -ErrorAction Stop | Where-Object {
            if ($_.Name -in $essenciais) { return $true }
            if ($_.Name -match $ignorar) { return $false }
            if ($_.ExitCode -in 0, 1077) { return $false }
            -not (Test-Path "HKLM:\SYSTEM\CurrentControlSet\Services\$($_.Name)\TriggerInfo")
        })
        if ($x.Count) {
            $det = ($x | ForEach-Object { "$($_.Name) (cod. $($_.ExitCode))" }) -join '; '
            Item 'SERVICO' 'Servicos' 'ATENCAO' $det 'Tentar iniciar o servico e ver o log de eventos.'
        } else { Item 'SERVICO' 'Servicos' 'OK' 'Nenhuma falha' '' }
    } catch { Item 'SERVICO' 'Servicos' 'NAO VERIFICADO' "$_" '' }

    # Rede
    try {
        $r = @(Get-CimInstance Win32_NetworkAdapterConfiguration -Filter 'IPEnabled=TRUE' -ErrorAction Stop)
        if ($r | Where-Object { $_.DefaultIPGateway }) { Item 'REDE' 'Rede' 'OK' 'Com IP e gateway' '' }
        else { Item 'REDE' 'Rede' 'ATENCAO' 'Nenhuma conexao com gateway' 'Verificar cabo, Wi-Fi e DHCP.' }
    } catch { Item 'REDE' 'Rede' 'NAO VERIFICADO' "$_" '' }
}

function Diagnosticar {
    $res = @(& $Diag)
    $al = @($res | Where-Object { $_.Status -eq 'ATENCAO' })
    $nv = @($res | Where-Object { $_.Status -eq 'NAO VERIFICADO' })
    if ($al.Count) { $txt = "$($al.Count) alerta(s): $(($al | ForEach-Object { $_.Item }) -join ', '). Veja a opcao 1." }
    elseif ($nv.Count) { $txt = 'Diagnostico incompleto.' }
    else { $txt = 'Nenhum alerta.' }
    if ($nv.Count) { $txt += " Nao verificado: $(($nv | ForEach-Object { $_.Item }) -join ', ')." }
    $txt | Set-Content (Join-Path $Raiz 'diagnostico.txt') -Encoding ASCII
    $res
}

function Tratar($a) {
    switch ($a.Codigo) {
        'DISCO' {
            if ((Read-Host 'Limpar temporarios do usuario com mais de 24h? (S/N)') -eq 'S') { LimparTemp }
            Start-Process cleanmgr.exe
        }
        'RAM' {
            Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 15 Name, Id, @{N = 'RAM_MB'; E = { [math]::Round($_.WorkingSet64 / 1MB) } } | Format-Table -AutoSize | Out-Host
            Start-Process taskmgr.exe
        }
        'DRIVER' { Start-Process devmgmt.msc }
        'REDE' { Start-Process ncpa.cpl }
        'SAUDE' {
            Get-PhysicalDisk | Format-Table FriendlyName, SerialNumber, MediaType, HealthStatus -AutoSize | Out-Host
            Write-Host 'Faca o backup dos dados antes de qualquer outro teste.'
        }
        'REINICIO' {
            if ((Read-Host 'Reiniciar em 60 segundos? (S/N)') -eq 'S') {
                shutdown.exe /r /t 60
                Write-Host 'Para cancelar: shutdown /a'
            }
        }
        'SERVICO' {
            foreach ($s in ($a.Detalhe -split '; ')) {
                $nome = $s -replace ' \(cod\. \d+\)$'
                if ((Read-Host "Iniciar o servico $nome? (S/N)") -ne 'S') { continue }
                try { Start-Service -Name $nome -ErrorAction Stop; Write-Host "$nome iniciado."; Registrar "Servico $nome iniciado" }
                catch { Write-Host "Nao iniciou: $($_.Exception.Message)" -ForegroundColor Yellow }
            }
        }
    }
}

function MenuSugestoes {
    while ($true) {
        Clear-Host
        Titulo 'SUGESTOES'
        Write-Host 'Verificando...'
        $res = Diagnosticar
        foreach ($i in $res) {
            $cor = switch ($i.Status) { 'OK' { 'Green' } 'ATENCAO' { 'Yellow' } default { 'Gray' } }
            Write-Host ('{0,-12}: {1} - {2}' -f $i.Item, $i.Status, $i.Detalhe) -ForegroundColor $cor
        }
        $al = @($res | Where-Object { $_.Status -eq 'ATENCAO' })
        Write-Host ('=' * 64)
        Write-Host '0 - Voltar'
        for ($n = 0; $n -lt $al.Count; $n++) { Write-Host "$($n + 1) - $($al[$n].Item): $($al[$n].Sugestao)" }
        Write-Host 'R - Verificar de novo'
        $op = Read-Host 'Escolha'
        if ($op -eq '0') { return }
        if ($op -match '^[1-9]\d?$' -and [int]$op -le $al.Count) { Tratar $al[[int]$op - 1]; Pausa }
    }
}

function PerfilLogado {
    $sid = $null
    $p = Get-CimInstance Win32_Process -Filter "Name='explorer.exe'" | Select-Object -First 1
    if ($p) { $sid = (Invoke-CimMethod -InputObject $p -MethodName GetOwnerSid).Sid }
    if ($sid) {
        $dir = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList\$sid" -ErrorAction SilentlyContinue).ProfileImagePath
        if ($dir) { return (Join-Path $dir 'AppData\Local') }
    }
    $env:LOCALAPPDATA
}

function LimparTemp {
    $pasta = Join-Path (PerfilLogado) 'Temp'
    if (-not (Test-Path -LiteralPath $pasta)) { Write-Host "Pasta nao encontrada: $pasta"; return }
    $corte = (Get-Date).AddHours(-24)
    $ok = 0; $uso = 0
    foreach ($i in Get-ChildItem -LiteralPath $pasta -Force) {
        if ($i.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
        if ($i.LastWriteTime -gt $corte) { continue }
        if ($i.PSIsContainer) {
            if (Get-ChildItem -LiteralPath $i.FullName -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -gt $corte } | Select-Object -First 1) { continue }
            cmd.exe /d /c rd /s /q "$($i.FullName)" 2>&1 | Out-Null
        } else { Remove-Item -LiteralPath $i.FullName -Force -ErrorAction SilentlyContinue }
        if (Test-Path -LiteralPath $i.FullName) { $uso++ } else { $ok++ }
    }
    Write-Host "$ok item(ns) removido(s), $uso em uso."
    Registrar "TEMP limpo em ${pasta}: $ok removidos, $uso em uso"
}

# ---------------- Consultas por CIM (local ou remoto) ----------------

function Resumo($s) {
    $c = Get-CimInstance Win32_ComputerSystem @s
    $o = Get-CimInstance Win32_OperatingSystem @s
    $b = Get-CimInstance Win32_BIOS @s
    $p = Get-CimInstance Win32_Processor @s
    $d = Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' @s
    [pscustomobject]@{
        Computador = $c.Name; Usuario = $c.UserName; Dominio = $c.Domain
        Fabricante = $c.Manufacturer; Modelo = $c.Model; Serial = $b.SerialNumber
        Windows = $o.Caption; Build = $o.BuildNumber
        Processador = (@($p | ForEach-Object { $_.Name }) -join '; ')
        RAM_GB = [math]::Round($c.TotalPhysicalMemory / 1GB, 1)
        Discos = (@($d | ForEach-Object { "$($_.DeviceID) $([math]::Round($_.FreeSpace / 1GB)) GB livres de $([math]::Round($_.Size / 1GB))" }) -join '; ')
        UltimoBoot = $o.LastBootUpTime
    }
}

function ConfigRede($s, $nome) {
    Get-CimInstance Win32_NetworkAdapterConfiguration -Filter 'IPEnabled=TRUE' @s | ForEach-Object {
        [pscustomobject]@{
            Computador = $nome; Adaptador = $_.Description; MAC = $_.MACAddress
            IP = $_.IPAddress -join ', '; Mascara = $_.IPSubnet -join ', '; Gateway = $_.DefaultIPGateway -join ', '
            DNS = $_.DNSServerSearchOrder -join ', '; DHCP = $_.DHCPEnabled; ServidorDHCP = $_.DHCPServer
        }
    }
}

function BitLocker($s, $nome) {
    $ns = 'root\cimv2\Security\MicrosoftVolumeEncryption'
    $estado = @{ 0 = 'Descriptografado'; 1 = 'Criptografado'; 2 = 'Criptografando'; 3 = 'Descriptografando'; 4 = 'Pausado'; 5 = 'Pausado' }
    $metodo = @{ 0 = '-'; 1 = 'AES128+D'; 2 = 'AES256+D'; 3 = 'AES128'; 4 = 'AES256'; 5 = 'Hardware'; 6 = 'XTS128'; 7 = 'XTS256' }
    try { $vols = @(Get-CimInstance -Namespace $ns -ClassName Win32_EncryptableVolume -ErrorAction Stop @s) }
    catch { Write-Host "${nome}: BitLocker nao disponivel ($($_.Exception.Message))" -ForegroundColor Yellow; return }
    foreach ($v in $vols) {
        if (-not $v.DriveLetter) { continue }
        $c = Invoke-CimMethod -InputObject $v -MethodName GetConversionStatus -ErrorAction SilentlyContinue @s
        $m = Invoke-CimMethod -InputObject $v -MethodName GetEncryptionMethod -ErrorAction SilentlyContinue @s
        $k = Invoke-CimMethod -InputObject $v -MethodName GetKeyProtectors -Arguments @{ KeyProtectorType = [uint32]3 } -ErrorAction SilentlyContinue @s
        $e = 'Bloqueado'; $pct = ''; $cif = ''; $chave = ''
        if ($c -and $c.ReturnValue -eq 0) { $e = $estado[[int]$c.ConversionStatus]; $pct = $c.EncryptionPercentage }
        if ($m -and $m.ReturnValue -eq 0) { $cif = $metodo[[int]$m.EncryptionMethod] }
        if ($k -and $k.ReturnValue -eq 0) { $chave = if (@($k.VolumeKeyProtectorID | Where-Object { $_ }).Count) { 'Sim' } else { 'Nao' } }
        $prot = switch ([int]$v.ProtectionStatus) { 0 { 'Desligada' } 1 { 'Ligada' } default { 'Desconhecida' } }
        if ($prot -eq 'Desligada' -and $e -eq 'Criptografado') { $prot = 'Suspensa' }
        [pscustomobject]@{ Computador = $nome; Unidade = $v.DriveLetter; Protecao = $prot; Estado = $e; Pct = $pct; Metodo = $cif; ChaveRecuperacao = $chave }
    }
}

function TpmBoot($s, $nome) {
    $t = Get-CimInstance -Namespace root\cimv2\Security\MicrosoftTpm -ClassName Win32_Tpm -ErrorAction SilentlyContinue @s
    $r = Invoke-CimMethod -Namespace root\cimv2 -ClassName StdRegProv -MethodName GetDWORDValue -ErrorAction SilentlyContinue -Arguments @{
        hDefKey = [uint32]2147483650; sSubKeyName = 'SYSTEM\CurrentControlSet\Control\SecureBoot\State'; sValueName = 'UEFISecureBootEnabled'
    } @s
    [pscustomobject]@{
        Computador = $nome
        TPM = if ($t) { 'Presente' } else { 'Nao encontrado' }
        TPM_Ativo = $t.IsEnabled_InitialValue
        TPM_Versao = ("$($t.SpecVersion)" -split ',')[0]
        SecureBoot = if (-not $r -or $r.ReturnValue -ne 0) { 'Indisponivel' } elseif ($r.uValue -eq 1) { 'Ligado' } else { 'Desligado' }
    }
}

$TesteRede = {
    function Porta($h, $p) {
        $c = New-Object Net.Sockets.TcpClient
        try { $c.ConnectAsync($h, $p).Wait(4000) -and $c.Connected } catch { $false } finally { $c.Close() }
    }
    function SimNao($v) { if ($v) { 'OK' } else { 'FALHOU' } }
    $gw = Get-CimInstance Win32_NetworkAdapterConfiguration -Filter 'IPEnabled=TRUE' | ForEach-Object { $_.DefaultIPGateway } | Where-Object { $_ -match '\.' } | Select-Object -First 1
    $dns = $false
    try { $dns = [bool][Net.Dns]::GetHostAddresses('www.microsoft.com') } catch { }
    $cs = Get-CimInstance Win32_ComputerSystem
    $dom = 'Fora do dominio'
    if ($cs.PartOfDomain) { $dom = SimNao (Test-ComputerSecureChannel -ErrorAction SilentlyContinue) }
    [pscustomobject]@{
        Computador = $env:COMPUTERNAME; Gateway = $gw
        PingGateway = if ($gw) { SimNao (Test-Connection $gw -Count 2 -Quiet) } else { 'Sem gateway' }
        DNS = SimNao $dns; Internet443 = SimNao (Porta 'www.microsoft.com' 443); Dominio = $dom
    }
}

# ---------------- Suporte remoto ----------------

function Portas($nomes, $porta) {
    $lista = foreach ($n in $nomes) {
        $c = New-Object Net.Sockets.TcpClient
        try { [pscustomobject]@{ Nome = $n; Cliente = $c; Tarefa = $c.ConnectAsync($n, $porta) } } catch { }
    }
    $fim = (Get-Date).AddSeconds(4)
    while ((Get-Date) -lt $fim -and @($lista | Where-Object { -not $_.Tarefa.IsCompleted }).Count) { Start-Sleep -Milliseconds 100 }
    foreach ($i in $lista) {
        if ($i.Tarefa.Status -eq 'RanToCompletion') { $i.Nome }
        $i.Cliente.Close()
    }
}

function MotivoErro($e) {
    $m = "$($e.Exception.Message)".Trim()
    if ($m -match 'denied|negado|0x80070005') { 'acesso negado. Use uma conta do dominio com admin nesse computador (opcao 2)' }
    elseif ($m -match 'RPC|0x800706BA') { 'WMI sem resposta (firewall do Windows no destino)' }
    else { $m }
}

function Aviso($n, $txt) { Write-Host "${n}: $txt" -ForegroundColor Yellow }

# Separa quem responde na rede antes de tentar qualquer coisa
function Disponiveis($nomes, $portas) {
    $ok = @{}
    foreach ($p in $portas) { $ok[$p] = @(Portas $nomes $p) }
    foreach ($n in $nomes) {
        $falta = @($portas | Where-Object { $n -notin $ok[$_] })
        if ($falta.Count) { Aviso $n "sem resposta na porta $($falta -join ' e ') (desligado, nome errado ou firewall)" }
        else { $n }
    }
}

function AbrirCim($n) {
    $p = @{ ComputerName = $n; OperationTimeoutSec = 30; ErrorAction = 'Stop'; SessionOption = (New-CimSessionOption -Protocol Dcom) }
    if ($script:Cred) { $p.Credential = $script:Cred }
    New-CimSession @p
}

function PastaAdmin($n) { "\\$n\ADMIN$" }

# So cria a unidade quando usa outra conta, para autenticar no compartilhamento.
# Os arquivos sao gravados direto no caminho de rede.
function AbrirAdmin($n, $nome) {
    if ($script:Cred) { [void](New-PSDrive -Name $nome -PSProvider FileSystem -Root (PastaAdmin $n) -Credential $script:Cred -Scope Global -ErrorAction Stop) }
    [void][IO.Directory]::GetFiles((PastaAdmin $n), 'win.ini')
}

function FecharAdmin($nome) {
    if (Get-PSDrive $nome -ErrorAction SilentlyContinue) { Remove-PSDrive $nome -Scope Global -Force -ErrorAction SilentlyContinue }
}

# Roda no destino: le os parametros, executa e grava o resultado
$Executor = @'
$base = Join-Path $PSScriptRoot '#ID#'
$p = @((Import-Clixml "$base.par").Lista)
$erro = $null; $dados = @()
$bloco = {
#BLOCO#
}
try { $dados = @(& $bloco @p) } catch { $erro = $_.Exception.Message }
[pscustomobject]@{ Dados = $dados; Erro = $erro } | Export-Clixml "$base.tmp" -Depth 4 -Encoding UTF8
Move-Item "$base.tmp" "$base.xml" -Force
'@

$TarefaXml = @'
<Task version="1.2" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo><Description>Suporte Unificado - consulta da T.I.</Description></RegistrationInfo>
  <Principals><Principal id="Author"><UserId>S-1-5-18</UserId><RunLevel>HighestAvailable</RunLevel></Principal></Principals>
  <Settings>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <ExecutionTimeLimit>PT30M</ExecutionTimeLimit>
  </Settings>
  <Actions Context="Author"><Exec>
    <Command>powershell.exe</Command>
    <Arguments>-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "#ARQ#"</Arguments>
  </Exec></Actions>
</Task>
'@

# Copia o comando pelo ADMIN$, roda como tarefa agendada e busca o resultado
function Rodar([scriptblock]$bloco, [object[]]$params = @(), $em = $script:Alvos, $limite = 180) {
    $jobs = @()
    foreach ($n in @(Disponiveis $em 135, 445)) {
        $id = 'SU_' + [guid]::NewGuid().ToString('N').Substring(0, 10)
        $j = [pscustomobject]@{ Nome = $n; Id = $id; Dir = [IO.Path]::Combine((PastaAdmin $n), 'SuporteUnificado'); Cim = $null; Inicio = $null; Criada = $false; Fim = $false }
        $jobs += $j
        try {
            $j.Cim = AbrirCim $n
            $win = (Get-CimInstance Win32_OperatingSystem -CimSession $j.Cim -ErrorAction Stop).WindowsDirectory
            AbrirAdmin $n $id
            [void][IO.Directory]::CreateDirectory($j.Dir)
            $utf8 = New-Object Text.UTF8Encoding $true
            $par = [Management.Automation.PSSerializer]::Serialize([pscustomobject]@{ Lista = $params })
            [IO.File]::WriteAllText([IO.Path]::Combine($j.Dir, "$id.par"), $par, $utf8)
            [IO.File]::WriteAllText([IO.Path]::Combine($j.Dir, "$id.ps1"), $Executor.Replace('#ID#', $id).Replace('#BLOCO#', $bloco.ToString()), $utf8)
            $xml = $TarefaXml.Replace('#ARQ#', "$win\SuporteUnificado\$id.ps1")
            [void](Register-ScheduledTask -TaskName $id -Xml $xml -CimSession $j.Cim -ErrorAction Stop)
            $j.Criada = $true
            Start-ScheduledTask -TaskName $id -CimSession $j.Cim -ErrorAction Stop
            $j.Inicio = Get-Date
        } catch { Aviso $n (MotivoErro $_); $j.Fim = $true }
    }
    try {
        while (@($jobs | Where-Object { -not $_.Fim }).Count) {
            foreach ($j in $jobs) {
                if ($j.Fim) { continue }
                $arq = [IO.Path]::Combine($j.Dir, "$($j.Id).xml")
                $seg = ((Get-Date) - $j.Inicio).TotalSeconds
                $parou = $false
                if ($seg -gt 10) {
                    $t = Get-ScheduledTask -TaskName $j.Id -CimSession $j.Cim -ErrorAction SilentlyContinue
                    $parou = $t -and "$($t.State)" -eq 'Ready'
                }
                if ([IO.File]::Exists($arq)) {
                    $j.Fim = $true
                    try {
                        $r = [Management.Automation.PSSerializer]::Deserialize([IO.File]::ReadAllText($arq))
                        if ($r.Erro) { Aviso $j.Nome $r.Erro }
                        foreach ($d in $r.Dados) { if ($null -ne $d) { $d | Add-Member PSComputerName $j.Nome -Force -PassThru } }
                    } catch { Aviso $j.Nome $_.Exception.Message }
                }
                elseif ($parou) { $j.Fim = $true; Aviso $j.Nome 'a tarefa terminou sem resultado (antivirus ou politica do PowerShell pode ter bloqueado)' }
                elseif ($seg -gt $limite) { $j.Fim = $true; Aviso $j.Nome "sem resultado em $limite segundos" }
            }
            Start-Sleep -Milliseconds 700
        }
    } finally {
        foreach ($j in $jobs) {
            if ($j.Criada) {
                Stop-ScheduledTask -TaskName $j.Id -CimSession $j.Cim -ErrorAction SilentlyContinue
                Unregister-ScheduledTask -TaskName $j.Id -CimSession $j.Cim -Confirm:$false -ErrorAction SilentlyContinue
            }
            try {
                # apaga os desta consulta e sobras com mais de 1 dia
                foreach ($f in [IO.Directory]::GetFiles($j.Dir, 'SU_*')) {
                    if ($f -like "*$($j.Id)*" -or [IO.File]::GetLastWriteTime($f) -lt (Get-Date).AddDays(-1)) { [IO.File]::Delete($f) }
                }
            } catch { }
            FecharAdmin $j.Id
            if ($j.Cim) { Remove-CimSession $j.Cim -ErrorAction SilentlyContinue }
        }
    }
}

function PorCim([scriptblock]$acao) {
    foreach ($n in @(Disponiveis $script:Alvos 135)) {
        $sessao = $null
        try { $sessao = AbrirCim $n; & $acao @{ CimSession = $sessao } $n }
        catch { Aviso $n (MotivoErro $_) }
        finally { if ($sessao) { Remove-CimSession $sessao } }
    }
}

function Confirmar($palavra, $txt) {
    Write-Host $txt -ForegroundColor Yellow
    Write-Host "Computadores: $($script:Alvos -join ', ')"
    (Read-Host "Digite $palavra para confirmar") -ceq $palavra
}

function EscolherAlvos {
    Write-Host '1 - Digitar nome(s), separados por virgula'
    Write-Host '2 - Ler de um arquivo TXT (um nome por linha)'
    Write-Host '3 - Buscar no Active Directory pelo inicio do nome'
    $nomes = @()
    switch (Read-Host 'Escolha') {
        '1' { $nomes = (Read-Host 'Computador(es)') -split '[,;\s]+' }
        '2' {
            $arq = (Read-Host 'Caminho do arquivo').Trim('"', ' ')
            if ($arq -and (Test-Path -LiteralPath $arq)) { $nomes = Get-Content -LiteralPath $arq }
            else { Write-Host 'Arquivo nao encontrado.' }
        }
        '3' {
            $ini = (Read-Host 'Inicio do nome (ex.: SOR-TI)') -replace '[^A-Za-z0-9\-_]'
            if (-not $ini) { Write-Host 'Informe ao menos uma letra.'; break }
            try {
                # so estacoes ativas, sem servidores
                $b = [adsisearcher]"(&(objectCategory=computer)(name=$ini*)(operatingSystem=Windows 1*)(!(userAccountControl:1.2.840.113556.1.4.803:=2)))"
                $b.PageSize = 500
                [void]$b.PropertiesToLoad.Add('name')
                $achou = @($b.FindAll() | ForEach-Object { "$($_.Properties['name'][0])" } | Sort-Object)
                Write-Host "$($achou.Count) encontrado(s). Verificando quais respondem..."
                if ($achou.Count) { $nomes = @(Portas $achou 135) }
                Write-Host "$($nomes.Count) respondendo na rede."
            } catch { Write-Host "Falha na consulta ao AD: $($_.Exception.Message)" }
        }
    }
    $bons = @()
    foreach ($n in $nomes) {
        $n = "$n".Trim()
        if (-not $n) { continue }
        if ($n -match '^[A-Za-z0-9][A-Za-z0-9._\-]{0,253}$') { $bons += $n.ToUpper() }
        else { Write-Host "Nome invalido ignorado: $n" }
    }
    if ($bons.Count) {
        $script:Alvos = @($bons | Select-Object -Unique)
        Write-Host "Selecionado(s): $($script:Alvos -join ', ')"
    } else { Write-Host 'Selecao nao alterada.' }
}

function TestarConexao {
    $ok = @{}
    foreach ($p in 135, 445, 3389) { $ok[$p] = @(Portas $script:Alvos $p) }
    Mostrar ($script:Alvos | ForEach-Object {
        $n = $_
        $ip = ''
        try { $ip = ([Net.Dns]::GetHostAddresses($n) | Where-Object { $_.AddressFamily -eq 'InterNetwork' } | Select-Object -First 1).IPAddressToString } catch { }
        $ping = $false
        if ($ip) { $ping = Test-Connection $ip -Count 1 -Quiet }
        $wmi = 'Sem resposta'; $adm = 'Sem resposta'
        if ($n -in $ok[135]) { try { Remove-CimSession (AbrirCim $n); $wmi = 'OK' } catch { $wmi = 'Falhou'; Aviso "$n (WMI)" (MotivoErro $_) } }
        if ($n -in $ok[445]) { try { AbrirAdmin $n 'SU_teste'; FecharAdmin 'SU_teste'; $adm = 'OK' } catch { $adm = 'Falhou'; Aviso "$n (ADMIN$)" (MotivoErro $_) } }
        [pscustomobject]@{ Computador = $n; IP = $ip; Ping = $ping; WMI = $wmi; Admin = $adm; AreaRemota = $n -in $ok[3389] }
    })
}

# ---------------- Windows Update remoto ----------------

$Buscar = {
    try {
        $wsus = (Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' -ErrorAction SilentlyContinue).WUServer
        $origem = if ($wsus) { 'WSUS' } else { 'Microsoft' }
        $r = (New-Object -ComObject Microsoft.Update.Session).CreateUpdateSearcher().Search('IsInstalled=0 and IsHidden=0')
        if (-not $r.Updates.Count) {
            [pscustomobject]@{ Computador = $env:COMPUTERNAME; KB = '-'; Tipo = '-'; MB = 0; Origem = $origem; Titulo = 'Em dia' }
        }
        foreach ($u in $r.Updates) {
            [pscustomobject]@{
                Computador = $env:COMPUTERNAME
                KB = @($u.KBArticleIDs | ForEach-Object { "KB$_" }) -join ','
                Tipo = if ($u.Type -eq 2) { 'Driver' } elseif ($u.BrowseOnly) { 'Opcional' } else { 'Sistema' }
                MB = [math]::Round($u.MaxDownloadSize / 1MB); Origem = $origem; Titulo = $u.Title
            }
        }
    } catch {
        [pscustomobject]@{ Computador = $env:COMPUTERNAME; KB = '-'; Tipo = 'ERRO'; MB = 0; Origem = $origem; Titulo = $_.Exception.Message }
    }
}

# Roda no computador de destino, como SYSTEM. O Windows nao deixa baixar nem
# instalar atualizacao pela rede. A tarefa fica separada porque demora.
$Instalador = {
    $arq = Join-Path $env:SystemRoot 'SuporteUnificado\status.json'
    function Status($fase, $det, $itens = @(), $reiniciar = $false) {
        [pscustomobject]@{ Fase = $fase; Detalhe = $det; Reiniciar = $reiniciar; Hora = (Get-Date -Format 'dd/MM HH:mm'); Itens = @($itens) } |
            ConvertTo-Json -Depth 4 | Set-Content $arq -Encoding UTF8
    }
    try {
        Status 'Buscando' ''
        $s = New-Object -ComObject Microsoft.Update.Session
        $r = $s.CreateUpdateSearcher().Search("IsInstalled=0 and IsHidden=0 and Type='Software' and BrowseOnly=0")
        $lista = New-Object -ComObject Microsoft.Update.UpdateColl
        foreach ($u in $r.Updates) {
            # troca de versao do Windows fica de fora
            if (@($u.Categories | Where-Object { $_.CategoryID -eq '3689bdc8-b205-4af4-8d4a-a63924c5e9d5' }).Count) { continue }
            if ($u.InstallationBehavior.CanRequestUserInput) { continue }
            if (-not $u.EulaAccepted) { $u.AcceptEula() }
            [void]$lista.Add($u)
        }
        if (-not $lista.Count) { Status 'Concluido' 'Nada para instalar'; return }

        Status 'Baixando' "$($lista.Count) atualizacao(oes)"
        $b = $s.CreateUpdateDownloader()
        $b.Updates = $lista
        [void]$b.Download()
        $prontas = New-Object -ComObject Microsoft.Update.UpdateColl
        foreach ($u in $lista) { if ($u.IsDownloaded) { [void]$prontas.Add($u) } }
        if (-not $prontas.Count) { Status 'Erro' 'Nenhuma atualizacao foi baixada'; return }

        Status 'Instalando' "$($prontas.Count) de $($lista.Count)"
        $i = $s.CreateUpdateInstaller()
        $i.Updates = $prontas
        $res = $i.Install()
        $falhas = $lista.Count - $prontas.Count
        $itens = for ($n = 0; $n -lt $prontas.Count; $n++) {
            $c = $res.GetUpdateResult($n).ResultCode
            if ($c -notin 2, 3) { $falhas++ }
            "$(if ($c -in 2, 3) { 'OK' } else { 'FALHOU' }) - $($prontas.Item($n).Title)"
        }
        Status 'Concluido' "$($lista.Count - $falhas) instalada(s), $falhas com falha" $itens $res.RebootRequired
    } catch { Status 'Erro' $_.Exception.Message }
}

$Iniciar = {
    param($codigo)
    function Resp($r) { [pscustomobject]@{ Computador = $env:COMPUTERNAME; Resultado = $r } }
    try {
        if ((Get-CimInstance Win32_OperatingSystem).ProductType -ne 1) { return (Resp 'Ignorado: servidor') }
        if (@(Get-CimInstance Win32_Battery | Where-Object { $_.BatteryStatus -eq 1 }).Count) { return (Resp 'Ignorado: notebook fora da tomada') }
        $livre = (Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$env:SystemDrive'").FreeSpace / 1GB
        if ($livre -lt 8) { return (Resp "Ignorado: so $([math]::Round($livre, 1)) GB livres") }
        $nome = 'SuporteUnificado_Update'
        $t = Get-ScheduledTask -TaskName $nome -ErrorAction SilentlyContinue
        if ($t -and "$($t.State)" -eq 'Running') { return (Resp 'Ja estava em andamento') }

        # pasta dentro do Windows: usuario comum nao consegue alterar
        $dir = Join-Path $env:SystemRoot 'SuporteUnificado'
        [void](New-Item $dir -ItemType Directory -Force -ErrorAction Stop)
        Remove-Item "$dir\status.json" -Force -ErrorAction SilentlyContinue
        Set-Content "$dir\atualizar.ps1" $codigo -Encoding UTF8 -ErrorAction Stop
        $acao = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -NonInteractive -ExecutionPolicy Bypass -File `"$dir\atualizar.ps1`""
        $conta = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
        $conf = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Hours 4)
        [void](Register-ScheduledTask -TaskName $nome -Action $acao -Principal $conta -Settings $conf -Force -ErrorAction Stop)
        Start-ScheduledTask -TaskName $nome -ErrorAction Stop
        Resp 'Iniciado'
    } catch { Resp "Erro: $($_.Exception.Message)" }
}

$Acompanhar = {
    $dir = Join-Path $env:SystemRoot 'SuporteUnificado'
    $nome = 'SuporteUnificado_Update'
    $t = Get-ScheduledTask -TaskName $nome -ErrorAction SilentlyContinue
    $roda = $t -and "$($t.State)" -eq 'Running'
    $s = $null
    if (Test-Path "$dir\status.json") { try { $s = Get-Content "$dir\status.json" -Raw -Encoding UTF8 | ConvertFrom-Json } catch { } }
    $fase = if ($s) { $s.Fase } elseif ($roda) { 'Iniciando' } elseif ($t) { 'Erro: a tarefa nao rodou' } else { 'Nenhuma instalacao' }
    if ($s -and -not $roda -and $s.Fase -notin 'Concluido', 'Erro') { $fase = "Interrompido ($($s.Fase))" }
    [pscustomobject]@{
        Computador = $env:COMPUTERNAME; Fase = $fase; Detalhe = $s.Detalhe; Reiniciar = if ($s.Reiniciar) { 'Sim' } else { 'Nao' }
        Hora = $s.Hora; Itens = @($s.Itens) -join "`n"
    }
    if ($t -and -not $roda -and $s.Fase -in 'Concluido', 'Erro') {
        Unregister-ScheduledTask -TaskName $nome -Confirm:$false -ErrorAction SilentlyContinue
        Remove-Item "$dir\atualizar.ps1" -Force -ErrorAction SilentlyContinue
    }
}

function MenuRemoto {
    while ($true) {
        Clear-Host
        Titulo 'SUPORTE REMOTO'
        $sel = if ($script:Alvos.Count -eq 0) { 'nenhum' } elseif ($script:Alvos.Count -le 4) { $script:Alvos -join ', ' } else { "$($script:Alvos.Count) computadores ($($script:Alvos[0]), $($script:Alvos[1])...)" }
        Write-Host "Selecionado: $sel"
        Write-Host "Conta      : $(if ($script:Cred) { $script:Cred.UserName } else { "$env:USERDOMAIN\$env:USERNAME" })"
        Write-Host @'
================================================================
 0 - Voltar
 1 - Selecionar computador(es)     2 - Usar outra conta
 3 - Testar conexao
--- Informacoes ------------------------------------------------
 4 - Resumo e configuracoes        5 - BitLocker, TPM, Secure Boot
 6 - Configuracao de rede          7 - Teste de conectividade
 8 - Diagnostico e sugestoes       9 - Processos por RAM
10 - Eventos de erro (24h)        11 - Programas instalados
--- Atualizacoes do Windows ------------------------------------
12 - Verificar pendentes          13 - Instalar
14 - Acompanhar instalacao        15 - Ultimas instaladas
--- Acoes ------------------------------------------------------
16 - GPUpdate                     17 - Limpar cache DNS
18 - Reiniciar um servico         19 - Reiniciar computador
20 - Cancelar reinicio            21 - Area de Trabalho Remota
22 - Assistencia Remota           23 - Exportar ultima consulta
================================================================
'@
        $op = Read-Host 'Escolha'
        if ($op -eq '0') { return }
        if ($op -notmatch '^([1-9]|1\d|2[0-3])$') { continue }
        if ($op -notin '1', '2', '23' -and -not $script:Alvos.Count) { Write-Host 'Selecione um computador primeiro (opcao 1).'; Pausa; continue }
        if ($op -notin '1', '2', '3', '23') { Registrar "Remoto, opcao $op em: $($script:Alvos -join ', ')" }
        if ($op -notin '1', '2', '21', '22', '23') { Write-Host 'Aguarde...' }
        try { AcaoRemota $op } catch { Write-Host "Erro: $($_.Exception.Message)" -ForegroundColor Yellow }
        Pausa
    }
}

function AcaoRemota($op) {
    switch ($op) {
        '1' { EscolherAlvos }
        '2' {
            $script:Cred = $null
            $script:Cred = Get-Credential -Message 'Conta com admin nos computadores. Cancele para usar a atual.'
        }
        '3' { TestarConexao }
        '4' { Mostrar (PorCim { param($s, $n) Resumo $s }) -Lista }
        '5' {
            $tpm = PorCim { param($s, $n) TpmBoot $s $n }
            Mostrar $tpm
            Mostrar (PorCim { param($s, $n) BitLocker $s $n })
        }
        '6' { Mostrar (PorCim { param($s, $n) ConfigRede $s $n }) -Lista }
        '7' { Mostrar (Rodar $TesteRede | Select-Object Computador, Gateway, PingGateway, DNS, Internet443, Dominio) }
        '8' { Mostrar (Rodar $Diag | Sort-Object PSComputerName | Select-Object @{N = 'Computador'; E = { $_.PSComputerName } }, Item, Status, Detalhe, Sugestao) }
        '9' {
            Mostrar (Rodar {
                Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 10 Name, Id, @{N = 'RAM_MB'; E = { [math]::Round($_.WorkingSet64 / 1MB) } }
            } | Select-Object @{N = 'Computador'; E = { $_.PSComputerName } }, Name, Id, RAM_MB)
        }
        '10' {
            Mostrar (Rodar {
                Get-WinEvent -FilterHashtable @{ LogName = 'System', 'Application'; Level = 1, 2; StartTime = (Get-Date).AddHours(-24) } -MaxEvents 200 -ErrorAction SilentlyContinue |
                    Group-Object ProviderName, Id | Sort-Object Count -Descending | Select-Object -First 15 | ForEach-Object {
                        $e = $_.Group[0]
                        $m = ("$($e.Message)" -split "`r?`n")[0]
                        [pscustomobject]@{ Qtd = $_.Count; Ultimo = $e.TimeCreated.ToString('dd/MM HH:mm'); Id = $e.Id; Origem = $e.ProviderName; Mensagem = $m }
                    }
            } | Select-Object @{N = 'Computador'; E = { $_.PSComputerName } }, Qtd, Ultimo, Id, Origem, Mensagem)
        }
        '11' {
            $f = Read-Host 'Parte do nome (Enter para todos)'
            Mostrar (Rodar {
                param($f)
                Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
                    Where-Object { $_.DisplayName -and -not $_.SystemComponent -and $_.DisplayName.IndexOf($f, [StringComparison]::OrdinalIgnoreCase) -ge 0 } |
                    Sort-Object DisplayName -Unique | Select-Object DisplayName, DisplayVersion, Publisher
            } @($f) | Select-Object @{N = 'Computador'; E = { $_.PSComputerName } }, DisplayName, DisplayVersion, Publisher)
        }
        '12' { Mostrar (Rodar $Buscar -limite 900 | Sort-Object Computador | Select-Object Computador, KB, Tipo, MB, Origem, Titulo) }
        '13' {
            if ($script:Alvos.Count -gt 30) { Write-Host 'Selecione no maximo 30 computadores por vez.'; return }
            if (-not (Confirmar 'ATUALIZAR' 'Instala as atualizacoes pendentes, sem drivers, sem opcionais e sem reiniciar.')) { Write-Host 'Cancelado.'; return }
            Mostrar (Rodar $Iniciar @($Instalador.ToString()) | Select-Object Computador, Resultado)
            Write-Host 'Use a opcao 14 para acompanhar.'
        }
        '14' {
            $r = @(Rodar $Acompanhar)
            Mostrar ($r | Select-Object Computador, Fase, Detalhe, Reiniciar, Hora)
            foreach ($i in $r) { if ($i.Itens) { Write-Host "$($i.Computador):`n$($i.Itens)" } }
        }
        '15' {
            Mostrar (Rodar {
                Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 10 HotFixID, Description, InstalledOn
            } | Select-Object @{N = 'Computador'; E = { $_.PSComputerName } }, HotFixID, Description, InstalledOn)
        }
        '16' { Mostrar (Rodar -limite 300 { [pscustomobject]@{ Computador = $env:COMPUTERNAME; Saida = (cmd.exe /c 'echo n|gpupdate /force' | Where-Object { $_ }) -join ' ' } } | Select-Object Computador, Saida) }
        '17' { Mostrar (Rodar { Clear-DnsClientCache; [pscustomobject]@{ Computador = $env:COMPUTERNAME; Resultado = 'Cache DNS limpo' } } | Select-Object Computador, Resultado) }
        '18' {
            $sv = (Read-Host 'Nome do servico (ex.: Spooler)').Trim()
            if ($sv -notmatch '^[\w .\-$]+$') { Write-Host 'Nome invalido.'; return }
            if (-not (Confirmar 'SIM' "Reiniciar o servico $sv.")) { Write-Host 'Cancelado.'; return }
            Mostrar (Rodar {
                param($sv)
                $r = try { Restart-Service -Name $sv -Force -ErrorAction Stop; "$((Get-Service -Name $sv).Status)" } catch { $_.Exception.Message }
                [pscustomobject]@{ Computador = $env:COMPUTERNAME; Servico = $sv; Resultado = $r }
            } @($sv) | Select-Object Computador, Servico, Resultado)
        }
        '19' {
            $quem = @(Rodar { $c = Get-CimInstance Win32_ComputerSystem; [pscustomobject]@{ Computador = $c.Name; Usuario = $c.UserName } })
            if (-not $quem.Count) { return }
            Mostrar ($quem | Select-Object Computador, Usuario)
            if (-not (Confirmar 'REINICIAR' 'O usuario recebe um aviso e o computador reinicia em 5 minutos.')) { Write-Host 'Cancelado.'; return }
            Mostrar (Rodar {
                $o = shutdown.exe /r /t 300 /c 'Suporte de TI: este computador sera reiniciado em 5 minutos. Salve seus arquivos.' 2>&1
                [pscustomobject]@{ Computador = $env:COMPUTERNAME; Resultado = if ($LASTEXITCODE) { "$o" } else { 'Reinicio agendado' } }
            } | Select-Object Computador, Resultado)
        }
        '20' {
            Mostrar (Rodar {
                $o = shutdown.exe /a 2>&1
                [pscustomobject]@{ Computador = $env:COMPUTERNAME; Resultado = if ($LASTEXITCODE) { "$o" } else { 'Reinicio cancelado' } }
            } | Select-Object Computador, Resultado)
        }
        { $_ -in '21', '22' } {
            if ($script:Alvos.Count -ne 1) { Write-Host 'Selecione apenas um computador para esta opcao.'; return }
            if ($op -eq '21') { Write-Host 'A sessao do usuario sera bloqueada durante o acesso.'; Start-Process mstsc.exe "/v:$($script:Alvos[0])" }
            else { Start-Process msra.exe "/offerra $($script:Alvos[0])" }
        }
        '23' {
            if (-not $script:Ultimo) { Write-Host 'Faca uma consulta antes.'; return }
            $arq = Join-Path $Raiz "Relatorios\Remoto_$(Get-Date -Format yyyyMMdd_HHmmss).csv"
            $script:Ultimo | Export-Csv $arq -NoTypeInformation -Delimiter ';' -Encoding UTF8
            Write-Host "Salvo em: $arq"
        }
    }
}

switch ($env:SU_ACAO) {
    'DIAG' { [void](Diagnosticar) }
    'DIAG_TEXTO' { & $Diag | Format-List Item, Status, Detalhe, Sugestao }
    'SUGESTOES' { MenuSugestoes }
    'PERFIL' { PerfilLogado | Set-Content (Join-Path $Raiz 'perfil.txt') -Encoding Default }
    'LIMPAR_TEMP' { LimparTemp }
    'RESUMO' { Resumo @{} | Format-List }
    'SEGURANCA' { BitLocker @{} $env:COMPUTERNAME | Format-Table -AutoSize; TpmBoot @{} $env:COMPUTERNAME | Format-List }
    'REDE' { ConfigRede @{} $env:COMPUTERNAME | Format-List }
    'CONECTIVIDADE' { & $TesteRede | Format-List }
    'REMOTO' { MenuRemoto }
}
