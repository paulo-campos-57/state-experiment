# HTTP Statelessness Experiment
 
<div align="center">
 
<img src="https://img.shields.io/badge/Node.js-339933?style=for-the-badge&logo=nodedotjs&logoColor=white" alt="Node.js" />
<img src="https://img.shields.io/badge/curl-073551?style=for-the-badge&logo=curl&logoColor=white" alt="curl" />
 
**A minimal HTTP server that shows how an application adds state to the stateless HTTP protocol.**
 
</div>
 
---
 
## English
 
### About
 
This repository is part of the study **"Web Authentication Architectures: A Comparative Study between Statefulness (Sessions/Cookies) and Statelessness (JWT)"**.
 
The experiment supports Section 3.4, *The problem for authentication*. It shows that:
 
- HTTP requests are independent of each other;
- keeping state on the server does not, by itself, identify a client;
- a client is only recognized when the application issues an identifier (a cookie) and the client sends it back;
- reusing the same TCP connection does not create identity at the application level.
 
### Requirements
 
- Node.js 18 or later (no external dependencies)
- curl
 
Check the installed versions:
 
```bash
node -v
curl --version
```
 
### Structure
 
```text
.
├── server.js
├── run-tests.sh
└── README.md
```
 
| Route | Behavior |
| :--- | :--- |
| `/stateless` | Returns the server time. Requests are not related to each other. |
| `/counter` | Global request counter shared by all clients. |
| `/session-counter` | Creates a session identifier (`sid`), sends it in `Set-Cookie` and recognizes the client when the cookie is returned. |
 
### Running
 
Start the server in one terminal:
 
```bash
node server.js
```
 
Expected output:
 
```text
Server listening on http://localhost:3000
```
 
In a second terminal, run all tests with the script:
 
```bash
bash run-tests.sh
```
 
The script runs tests A to E in order and saves each output to `logs/`:
 
| File | Content |
| :--- | :--- |
| `logs/environment.txt` | Node.js, curl and operating system versions. |
| `logs/test-a.txt` ... `logs/test-e.txt` | Full `curl` output of each test. |
 
To check the main result (test C):
 
```bash
grep -E "Cookie|Session" logs/test-c.txt
```
 
The same `sid` must appear in `Set-Cookie` and `Cookie`, and the second response must be `Session recognized`.
 
Stop the server with `Ctrl+C`.
 
> **Windows:** the script requires a Bash shell (Git Bash or WSL).
 
### Tests
 
The script runs the following tests. They can also be run manually, one command at a time. On Windows PowerShell, use `curl.exe` instead of `curl`.
 
**A. Stateless route**
 
```bash
curl -v http://localhost:3000/stateless
curl -v http://localhost:3000/stateless
```
 
No header identifies the client, and no `Set-Cookie` is sent.
 
**B. Global counter**
 
```bash
curl http://localhost:3000/counter
curl http://localhost:3000/counter
```
 
The count increases, but the server cannot tell which client sent each request.
 
**C. Session with cookie**
 
```bash
curl -v -c cookies.txt -b cookies.txt http://localhost:3000/session-counter
curl -v -c cookies.txt -b cookies.txt http://localhost:3000/session-counter
```
 
The first response contains `Set-Cookie: sid=...`. The second request sends `Cookie: sid=...` and the server answers `Session recognized`.
 
**D. Session without cookie storage**
 
```bash
curl http://localhost:3000/session-counter
```
 
The server answers `Session created`: without the cookie, it is a new client.
 
**E. Same connection, different sessions**
 
```bash
curl -v http://localhost:3000/session-counter http://localhost:3000/session-counter
```
 
curl reports `Re-using existing connection`, but each response creates a new `sid`.
 
When running test C manually, delete `cookies.txt` before repeating it. The script does this automatically.
 
### Limitations
 
- Sessions are kept in memory and are lost when the server restarts.
- The cookie does not use the `Secure` and `SameSite` attributes.
- There is no real authentication; the server only identifies an anonymous client.
 
These limitations are intentional and are discussed in the study.
 
---
 
## Português
 
### Sobre
 
Este repositório faz parte do estudo **"Arquiteturas de Autenticação Web: Um Estudo Comparativo entre Statefulness (Sessions/Cookies) e Statelessness (JWT)"**.
 
O experimento apoia a seção 3.4, *O problema para a autenticação*, e mostra que:
 
- as requisições HTTP são independentes entre si;
- guardar estado no servidor não basta para identificar um cliente;
- o cliente só é reconhecido quando a aplicação emite um identificador (um *cookie*) e o cliente o devolve;
- reaproveitar a mesma conexão TCP não gera identidade na camada de aplicação.
 
### Requisitos
 
- Node.js 18 ou superior (sem dependências externas)
- curl
 
Verifique as versões instaladas:
 
```bash
node -v
curl --version
```
 
### Estrutura
 
```text
.
├── server.js
├── run-tests.sh
└── README.md
```
 
| Rota | Comportamento |
| :--- | :--- |
| `/stateless` | Retorna a hora do servidor. As requisições não se relacionam. |
| `/counter` | Contador global de requisições, compartilhado por todos os clientes. |
| `/session-counter` | Cria um identificador de sessão (`sid`), envia-o em `Set-Cookie` e reconhece o cliente quando o *cookie* é devolvido. |
 
### Execução
 
Inicie o servidor em um terminal:
 
```bash
node server.js
```
 
Saída esperada:
 
```text
Server listening on http://localhost:3000
```
 
Em um segundo terminal, execute todos os testes com o script:
 
```bash
bash run-tests.sh
```
 
O script executa os testes A a E em ordem e salva cada saída em `logs/`:
 
| Arquivo | Conteúdo |
| :--- | :--- |
| `logs/environment.txt` | Versões do Node.js, do curl e do sistema operacional. |
| `logs/test-a.txt` ... `logs/test-e.txt` | Saída completa do `curl` em cada teste. |
 
Para conferir o resultado principal (teste C):
 
```bash
grep -E "Cookie|Session" logs/test-c.txt
```
 
O mesmo `sid` deve aparecer em `Set-Cookie` e em `Cookie`, e a segunda resposta deve ser `Session recognized`.
 
Encerre o servidor com `Ctrl+C`.
 
> **Windows:** o script exige um terminal Bash (Git Bash ou WSL).
 
### Testes
 
O script executa os testes abaixo. Eles também podem ser executados manualmente, um comando por vez. No PowerShell do Windows, use `curl.exe` em vez de `curl`.
 
**A. Rota sem estado**
 
```bash
curl -v http://localhost:3000/stateless
curl -v http://localhost:3000/stateless
```
 
Nenhum cabeçalho identifica o cliente, e nenhum `Set-Cookie` é enviado.
 
**B. Contador global**
 
```bash
curl http://localhost:3000/counter
curl http://localhost:3000/counter
```
 
O total aumenta, mas o servidor não sabe qual cliente enviou cada requisição.
 
**C. Sessão com cookie**
 
```bash
curl -v -c cookies.txt -b cookies.txt http://localhost:3000/session-counter
curl -v -c cookies.txt -b cookies.txt http://localhost:3000/session-counter
```
 
A primeira resposta contém `Set-Cookie: sid=...`. A segunda requisição envia `Cookie: sid=...`, e o servidor responde `Session recognized`.
 
**D. Sessão sem armazenar o cookie**
 
```bash
curl http://localhost:3000/session-counter
```
 
O servidor responde `Session created`: sem o *cookie*, trata-se de um novo cliente.
 
**E. Mesma conexão, sessões diferentes**
 
```bash
curl -v http://localhost:3000/session-counter http://localhost:3000/session-counter
```
 
O curl informa `Re-using existing connection`, mas cada resposta cria um novo `sid`.
 
Ao executar o teste C manualmente, apague o `cookies.txt` antes de repeti-lo. O script faz isso automaticamente.
 
### Limitações
 
- As sessões ficam em memória e se perdem quando o servidor é reiniciado.
- O *cookie* não usa os atributos `Secure` e `SameSite`.
- Não há autenticação de fato; o servidor apenas identifica um cliente anônimo.
 
Essas limitações são intencionais e são discutidas no estudo.
 
