Sempre fiquei me perguntando qual era a necessidade desses métodos, mas vamos pensar em um sistema maior.

Imagine uma aplicação com uma grande quantidade de usuários, pedidos, produtos e outras entidades. Durante a execução do sistema, diversos objetos são criados e manipulados em memória. Mas como o Java consegue identificar quando dois objetos representam a mesma entidade?

É aí que entram o `equals()` e o `hashCode()`.

O `equals()` define a regra utilizada para determinar quando dois objetos devem ser considerados iguais.

Já o `hashCode()` gera um valor numérico utilizado principalmente por estruturas baseadas em hash, como `HashSet` e `HashMap`, ajudando o Java a localizar e organizar esses objetos de maneira eficiente.

Dessa forma, `equals()` e `hashCode()` trabalham juntos para definir a identidade lógica dos objetos dentro da aplicação.

Exemplo 
if(exemplo.equals(exemplo2))

aqui conseguimos comparar o que e o mesmo item e também caso precise ter um controle individual desses itens o sistema contem com o hashcode dessas entidades.