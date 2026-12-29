# Suporte Unificado

Programinha de suporte que desenvolvi para auxiliar nas minhas demandas do dia a dia no suporte de TI, reunindo num menu só as tarefas que eu mais uso no atendimento presencial e remoto.

É um arquivo `.bat` para Windows. Ao abrir, ele se copia localmente, pede elevação de administrador e mostra o menu inicial com duas frentes: suporte remoto e suporte presencial. Os logs e relatórios ficam salvos na máquina para consulta depois.

## Suporte presencial

- Sugestões e diagnóstico preventivo da máquina
- Informações do equipamento: hardware, discos, Windows, BIOS, serial, BitLocker, TPM e Secure Boot
- Rede e conectividade
- Limpeza de temporários e manutenção
- Energia e planos de energia
- Drivers e dispositivos
- Processos, serviços e eventos
- Utilitários do Windows
- Pacote de informações para anexar no chamado

## Suporte remoto

Funciona sem WinRM, usando WMI, compartilhamento administrativo e tarefa agendada:

- Seleção de computadores por nome, arquivo TXT ou Active Directory
- Teste de conexão e consultas de resumo, BitLocker, rede, conectividade, diagnóstico, processos, eventos e programas instalados
- Verificação, instalação e acompanhamento de atualizações do Windows em vários computadores
- Hotfixes, GPUpdate e limpeza de cache DNS
- Reinício de serviço e reinício do computador com aviso prévio ao usuário
- Área de Trabalho Remota e Assistência Remota
- Exportação da última consulta para CSV

## Como usar

Baixe o arquivo `Suporte_Unificado_v4.1.1.bat` e execute. Ele pede permissão de administrador porque várias consultas e ações de suporte precisam dela.

Versão atual: 4.1.1

Jean Lucca Machado da Silva
