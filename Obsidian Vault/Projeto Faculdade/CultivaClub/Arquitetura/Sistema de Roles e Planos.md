# Sistema de Roles e Planos

> Migrado de: `00 - Visao Geral/Pensamento do plano pro.md`

## Logica de Roles

- Ao se cadastrar, o usuario recebe automaticamente a role **USUARIO**
- Ao assinar o plano pro, recebe a role **USUARIOPRO** com acesso a funcionalidades extras

## Fluxo
```
Cadastro --> role: USUARIO (acesso basico)
    |
Assinatura Pro --> role: USUARIOPRO (acesso completo)
```

## Impacto nos Microsservicos

- **MS-1:** Gerencia as roles e o upgrade de USUARIO para USUARIOPRO
- **MS-2:** Valida a role do usuario para controle de acesso a cards PRO (via `validatorPRO`)
- Comunicacao de mudanca de role entre MS-1 e MS-2 via RabbitMQ

## Diagrama
- Ver: [[CultivaClub/Arquitetura/_Excalidraw/Arquitetura de roles]]

---
*Migrado em: 2026-04-11 pelo code-reviewer*
