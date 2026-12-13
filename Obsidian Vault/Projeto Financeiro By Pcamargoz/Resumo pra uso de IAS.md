**Objetivo do sistema**  
Um app financeiro pessoal (com possibilidade de uso por outras pessoas depois) que não trabalha com "contas a pagar/receber" tradicionais, mas sim com atualização diária manual de saldos, pra você ter clareza de quanto sobra e quanto está guardando.

**Stack técnica**  
Banco de dados PostgreSQL (NeonDB), front-end com Claude/Figma para design, back-end em Java Spring Boot, deploy do front em Cloudflare Pages e do back em Render/Railway ou uma VPS.

**Entidades e fluxo principal**

_Contas_ — você cadastra cada conta que possui (Nubank, Itaú, Pluxee etc), cada uma com seu próprio saldo.

_Saldo Geral_ — é a soma de todas as contas. Não é editado diretamente; ele é derivado.

_Regra de negócio central_ — toda vez que o saldo de uma conta individual é atualizado (entrada ou saída), o Saldo Geral precisa ser recalculado automaticamente como a soma de todas as contas. Essa é a regra que amarra tudo.

_Custos_ — lançamentos com descrição e valor, representando compromissos importantes do mês (aluguel, assinaturas, etc). Importante: você deixou claro que isso é diferente de "despesa rápida" — custos são só os itens relevantes/recorrentes, não qualquer gasto do dia a dia.

**Filosofia / diferencial do produto**  
Não é um app de fluxo de caixa com previsões e contas a pagar/receber. É atualização diária manual do saldo real, focado em consciência de quanto está sobrando e guardando — mais simples que apps como Mobills ou Organizze.

**Funcionalidades de engajamento (fase posterior)**  
E-mail automático de manhã e à noite como lembrete pra atualizar os saldos; geração de relatório periódico consolidando tudo (saldos, custos) que depois pode ser enviado pra uma IA financeira com acesso via Open Finance, pra gerar insights mais pontuais.

**Controle de usuário**  
Básico, pensado pra uso pessoal — mas estruturado pra eventualmente suportar outros usuários.