Sim. Para uso local, uma opção simples é o **mkcert**, que cria certificados confiáveis no seu computador e inclui os nomes/IPs usados na conexão no certificado.

1. Instale o mkcert e crie uma CA local:
   ```powershell
   mkcert -install
   ```
2. Gere o certificado do servidor, incluindo exatamente o endereço configurado no DBU:
   ```powershell
   mkcert -cert-file server.pem -key-file server-key.pem localhost 127.0.0.1
   ```
3. Configure o servidor Leto para usar `server.pem` e `server-key.pem`. Se iniciar o servidor pelo PowerShell:
   ```powershell
   $env:LETO_TLS_CERT = "C:\caminho\server.pem"
   $env:LETO_TLS_KEY  = "C:\caminho\server-key.pem"
   ```
4. Faça o cliente confiar na CA que assinou o certificado. Localize a pasta da CA com `mkcert -CAROOT` e configure:
   ```powershell
   $env:LETO_TLS_CA = "C:\caminho-da-CA\rootCA.pem"
   ```
   Inicie o DBU nesse mesmo ambiente para ele herdar a variável.

Se o Leto estiver instalado como **serviço Windows**, ele procura automaticamente os arquivos em uma pasta `certs` relativa ao executável: `certs\server.pem` (ou `certs\servidor.pem`) e `certs\server-key.pem`. O certificado ainda precisa ter o endereço usado pelo DBU — por exemplo, `127.0.0.1` ou `localhost` — nos nomes/IPs alternativos (SAN). **Não compartilhe `rootCA-key.pem`**; mantenha a chave privada do servidor protegida. TLS não faz fallback automático para o protocolo antigo.

No `.bat`, defina as variáveis **antes da linha que inicia o servidor**. Se a pasta `certs` fica ao lado do `.bat`:

```bat
@echo off
setlocal
set "LETO_TLS_CERT=%~dp0certs\server.pem"
set "LETO_TLS_KEY=%~dp0certs\server-key.pem"

rem Mantenha aqui o comando que você já usa para iniciar o LetoDBf:
letodb.exe
```

Troque `letodb.exe` pelo executável e pelos argumentos do seu comando atual. O Leto recebe as variáveis ao ser iniciado pelo `.bat`; o certificado e a chave precisam formar o mesmo par.

No `.bat` que inicia o **DBU**, configure também a CA gerada pelo mkcert, para o cliente confiar no servidor:

```bat
set "LETO_TLS_CA=C:\caminho-da-CA\rootCA.pem"
```

O certificado deve conter o nome ou IP que o DBU usa para se conectar ao servidor.