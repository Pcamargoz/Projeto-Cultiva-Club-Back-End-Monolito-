por que tão importante para os micro serviços aonde fica a centralização eficiente de configurações.

Em um sistema monolito , essas configurações são centralizada em um único tipo de configuração e já no sistema distribuídos essas configurações são gerenciadas por multi - plos serviços, cada um com seu próprio requisitos. Gerar tudo isso manualmente seria um caos.

O spring cloud permite que a centralização dessas configurações seja feita para todos em um repositorio unico para esse tipo de configuração para os multi plos serviços.

Aonde e composto por , config server e config clients. 

Config server > atua como um servidor central de configurações aonde armazena as propriedade necessárias para os serviços aonde geralmente e um repo do git. 
Config clients > são as aplicações que consomem o seu config por meio de integração direta aonde eles obtém as configurações em tempo de inicialização ou ate mesmo durante deploy execução. 

