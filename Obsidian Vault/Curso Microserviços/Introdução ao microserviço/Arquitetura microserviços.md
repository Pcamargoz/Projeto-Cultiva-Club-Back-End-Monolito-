Por ter uma grande flexibilidade eles podem se conectar ate uma ou mais tecnologias dependentes.

API GATEWAY :
Objetivo de ser fácil para interface e lidar com tudo para que a aplicação funcione 
pode lidar com cache , autenticação e etc...

As mudanças consideráveis em cada serviço a gente tem que ter em mente o escopo de qual serviço essa mudança pode afetar , tudo tem que ser avaliado para as diversas aplicações. 

os services são pequenas aplicações implantaveis de forma independente. 
Podem não possuir uma unica base de codigo 
Não necessariamente uma unica linguagem / framework

Se comunicam com protocolos leves:
HTTP , TCP , MENSAGERIA , XML , JSON, payloads.
Força o design de interfaces claras.

O service permite que a gente trabalhe verticalmente de acordo com as funcionalidades e também podendo ter serviços que realizam tarefas puramente técnicas como o serviço de E-mail. 
Sendo adequado para equipes multifuncionais. 

Fáceis de compreender , alterar , testar , versionar , implantar e etc.. Aonde permite que alguém que chegou hoje possa mexer tranquilamente com o código por equipes pequenas e multifuncionais ou mesmos indivíduos. 

Os services devem ser tolerant readers ou tolerant consumers aonde deve sempre permitir inovações e pensar como vai consumir nossos serviços e como pode aceitar inovações. 

Antitese da ESB (Enterprise service bus)
Não são orquestrados mas sim coreografados.

[[Persistência poliglota]]