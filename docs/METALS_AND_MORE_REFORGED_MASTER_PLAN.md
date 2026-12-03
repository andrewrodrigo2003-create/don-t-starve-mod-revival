# Metals and More Reforged — plano mestre de atualização

**Título original do pedido:** Metals and More – Reworked & Fixed  
**Nome provisório da atualização:** Metals and More Reforged  
**Mod:** `dst-mods/metals_and_reforged`  
**Status geral:** em desenvolvimento. Este documento é a lista mestre; não substitui nem reduz o pedido original.

> **ATUALIZAÇÃO CANÔNICA — 2026-12-03:** a candidata 2.9.7 permanece na PR #51 (draft/open), branch `feature/full-crafting-rework-localization-2026-11-12`; consulte HEAD e CI ao vivo no GitHub. A branch foi sincronizada com a main pelo merge commit `297161a50e3432e6a44d5cc94038a609fc0daedb` e está 0 commits atrás; a contagem à frente deve ser consultada ao vivo. `Metals and More Lua checks` passou no run `47127869884`, incluindo parsing Lua 5.1 de todos os arquivos MAM e do simulador, 35 suites Lua e 10 testes Python do runner DST Lab, teste de debuffable e pacote instalável. O wrapper `MapScreen.OnControl` preserva a tupla completa; o teste de integração passou. A duplicação de `AddComponentPostInit("debuffable")` foi removida e `AddDebuff`/`RemoveDebuff` agora encaminham os retornos originais. A auditoria AST passou em 30 testes, sem truncamento de tupla; o alerta de `self.altdamagecalc` foi classificado como callback escalar pelo próprio fluxo `CalcDamage`/`ApplyAltDamage`. A ferramenta forense passou em 13 testes e o contrato de minimapa em 8. O perfil antigo de contrato de combate está marcado como histórico por usar API reference build `722832`; o build DST observado em 03/12 é `27075228`. O pacote 2.9.7 é artefato de CI (artifact `15734106331`, SHA-256 `a69eb74759cea437729408a2e081e0685b47a462a59ae18a17788bf0041aa31c`), não release. Não houve merge para main, publicação nem validação no motor DST; L4 in-game/L5 multiplayer permanecem pendentes.
>
> **Decisão do usuário:** automação MAM da forja por W.O.B.O.T./W.I.N.bot e containers foi retirada porque a fundição em lotes já atende à necessidade. Não implementar integração substituta, abastecimento automático, fila programável ou coleta automática. Os robôs vanilla permanecem intactos. A página de automação foi removida do Livro de Metalurgia; documentos antigos de automação estão marcados como históricos. As seções 13 e 14 abaixo são propostas históricas supersedidas.
>

**Mapa de pesquisa da família Don't Starve — Parte 1:** [docs/research/DONT_STARVE_FAMILY_RESEARCH_MAP_PART1.md](research/DONT_STARVE_FAMILY_RESEARCH_MAP_PART1.md). Separa DS/RoG/SW/HAM como referências comparativas e mantém DST como única fonte técnica direta. O documento registra correções, evidências e pendências; não autoriza portar APIs entre jogos.

**Auditoria de wrappers e validade de API:** [DST-COMBAT-WRAPPER-CONTRACT-AUDIT.md](engineering/DST-COMBAT-WRAPPER-CONTRACT-AUDIT.md). O perfil antigo é histórico; os candidatos AST atuais exigem confirmação com a fonte/runtime correspondente ao build DST instalado.

## Regras que não podem ser quebradas

- Trabalhar exclusivamente no Metals and More.
- Não editar Uncompromising Mode, Hydrated/Dehydrated, Better Lucy, Woodie - Better Skill Tree, APIs ou qualquer outro mod. Compatibilidade deve ser feita do lado do Metals and More.
- Preservar mecânicas, materiais, identidade dos metais, receitas, progressão e custos originais, exceto quando uma mudança estiver explicitamente descrita neste plano e for necessária para corrigir um bug ou cumprir o pedido.
- Não criar farms fáceis, duplicação de drops, consumo gratuito, perda silenciosa de materiais ou atalhos que destruam a progressão.
- Não remover tempo, combustível, custo ou estações necessárias apenas por conveniência. QoL não deve trivializar a metalurgia.
- Não substituir código antigo sem investigar o comportamento e as dependências.
- Manter multiplayer e autoridade do servidor em mente: cliente pode prever/exibir, servidor decide e consome.
- Mudanças independentes devem ficar em branches separadas; verificar PRs/commits antes de editar arquivos compartilhados. Não sobrescrever, force-push, rebase histórico publicado ou fazer merge sem necessidade.
- Diferenciar sempre auditoria estática, teste de módulo real, harness comportamental, teste com APIs do DST e teste dentro do jogo. Nunca declarar compatibilidade integral sem teste real.
- A instalação de teste do usuário é o mundo **“mundo de testes de mod”**. Não presumir acesso ao computador local.
- O nome provisório “Metals and More Reforged” não deve ser alterado sem autorização.

## 1. Proveniência, autoria e direitos de uso

- [~] Criar arte vetorial original para o banner e ícone quadrado, sem reutilizar a arte legada; fontes SVG existem no PR #7, mas PNG exportados e KTEX ainda não foram entregues nem integrados.
- [ ] Converter o ícone quadrado para KTEX e substituir o `modicon.tex` legado somente após validação.
- [ ] Fazer inventário arquivo a arquivo de código, arte, sons, animações, textos e assets herdados.
- [ ] Separar claramente o que veio do rework de NevilleDST, o que veio do mod original de Benzoquinone e o que foi escrito do zero nesta atualização.
- [ ] Confirmar licença/autorizações aplicáveis antes de redistribuir publicamente qualquer código ou asset herdado; se não houver permissão documentada, substituir por implementação independente e assets originais.
- [ ] Preservar créditos corretos no `modinfo.lua`, Workshop e documentação até que a origem/licença de cada parte esteja resolvida.
- [ ] Não afirmar que a troca da capa torna o código herdado original ou impede reclamações.

**Cadeia identificada:** o rework 2.9.3 de NevilleDST declara que deriva de *Metals and More!* de Benzoquinone. As duas páginas de Workshop atualmente exibem aviso de remoção pela Steam; isso não prova que houve reclamação de direitos autorais. Ver `docs/ASSET_PROVENANCE_AND_COVER_ART.md`.
## 2. Restauração e identidade metalúrgica

- [x] Preservar a estrutura existente de minérios, poeiras, fragmentos, lingotes, ligas e materiais especiais no código atual.
- [ ] Comparar todas as receitas, ingredientes, tags, custos, prioridades, tempos, outputs e fontes de materiais com a versão original 2.9.3.
- [ ] Confirmar que cada metal mantém função e progressão próprias; não tornar um metal substituto universal.
- [ ] Auditar todas as receitas para evitar entradas sem custo, requisitos que não são consumidos e itens consumidos mais de uma vez.
- [ ] Revisar os materiais raros e as ligas avançadas sem remover suas etapas de processamento.
- [ ] Registrar qualquer divergência do original e a justificativa da correção.

**Já corrigido na fundição:** fallback de nitre com fragmentos de gemas, consumo do requisito lunar de moonglass, custo mínimo de junk dust e entrega do lote completo ao martelar uma forja pronta. PR #1 foi integrado à main.

## 3. Mineração e fontes de materiais

- [x] Há implementação de drops extras para rochas da superfície/lua, formações de cavernas, criaturas das ruínas, hounds, árvores/arbustos de mármore e tubarão.
- [x] Existe configuração geral e configuração por fonte; o modo aditivo é o padrão para preservar drops de outros mods.
- [x] PR #16 integra a correção de Rewrite originalmente preparada no PR #6 e adiciona harness Lua 5.1 que carrega os módulos reais `loot_guard.lua`, `modded_drops.lua` e `newrocks.lua`; testes in-game/UM Beta ainda pendentes.
- [x] Comparação estática confirmou que as 18 tabelas originais mantêm todos os nomes e pares item/chance.
- [x] Harness LuaTeX isolado da lógica de decisão passou 9 cenários; não executa o módulo completo nem o DST.
- [x] Existe opção para normalizar rolls repetidos, desligada por padrão para preservar as probabilidades originais.
- [ ] Auditar todas as probabilidades e quantidades contra o v2.9.3, incluindo rolagens repetidas e fases de crescimento.
- [ ] Confirmar que cada fonte é coerente com o material e com o risco da criatura/bioma.
- [ ] Verificar que recursos plantados ou renováveis não criam farms de minério não intencionais.
- [ ] Verificar que nenhum item vanilla ou drop de outro mod é removido no modo aditivo.
- [x] Confirmar por harness runtime as gates de Rewrite, com a ressalva de que a substituição de loot tables é comportamento legado e ainda exige validação em mundo real.
- [ ] Testar cada fonte com as opções geral e individuais desligadas/ligadas.

### Reguladores independentes de criaturas e integrações de mods

- [x] Separar os reguladores de Cavaleiro, Torre, Bispo e sucata de xadrez; o controle geral das Ruínas continua como interruptor mestre opcional.
- [x] Separar Cão de Fogo e Cão de Gelo; cada espécie possui interruptor e multiplicador próprios, preservando o modo Auto/Sempre do Uncompromising Mode como controle de compatibilidade geral.
- [x] Adicionar Slurtle e Snurtle como fontes raras e independentes de poeira de ferro (8% e 12% de chance base, respectivamente), sem lingotes e sem substituir loot vanilla.
- [x] Aplicar os multiplicadores de chance no nascimento da entidade, após leitura da configuração do servidor; cada fonte usa seu próprio regulador.
- [x] Declarar as opções estaticamente no modinfo. A presença/ausência de outro mod não remove opções do menu; somente a execução do adaptador depende da presença do mod/prefab.
- [ ] Para cada integração externa futura, exigir uma chave de ativação e regulador de chance/quantidade exclusivos, mesmo quando o mod correspondente não estiver instalado.
- [ ] Confirmar prefabs e componentes de Slurtle/Snurtle no build ativo do DST e testar em servidor dedicado/multiplayer.

### Expansao de fontes secundarias de minerio (2.9.7)

- [x] Adicionar Rocky selvagem como fonte secundaria de poeira de cobre (20%) e poeira de ferro (5%); Rockys seguindo jogadores ficam excluidos para impedir farm de companheiros.
- [x] Adicionar escombros naturais de cavernas (`rubble`) como interacao de mineracao: poeira de cobre (15%) e poeira de ferro (5%), preservando os drops vanilla.
- [x] Adicionar as quatro variantes de estatuas antigas das Ruinas como interacao de mineracao: poeira de cobre (15%) e poeira de ferro (5%), sem alterar gemas ou Thulecite.
- [x] Cada nova fonte tem interruptor independente e multiplicador de chance de 25% a 150%, validado no modulo central; modo aditivo por padrao e sem substituicao de loot compartilhado.
- [x] As tres fontes sao secundarias: nao concedem lingotes garantidos nem substituem as fontes principais de cobre/ferro.
- [ ] Executar harness atualizado e CI; confirmar os componentes reais no build ativo do DST e testar no mundo "mundo de testes de mod".
- [ ] Medir expectativa de drops por hora/bioma e ajustar somente se a simulacao ou teste in-game revelar excesso ou escassez.

## 4. Forja em lotes e previsão

- [x] Existe cálculo de lote, limite por operação, crescimento de tempo, previsão de produto/quantidade e comunicação do plano do servidor via netvar.
- [x] A previsão lê a netvar por `:value()`, não como função.
- [x] Há simulações documentadas de receitas, consumo e divisão de outputs.
- [ ] Validar todas as receitas e combinações ambíguas com o algoritmo real de consumo.
- [ ] Confirmar limites individuais de cada produto, limite global e arredondamento de pilhas.
- [ ] Confirmar que o tempo de fundição cresce de acordo com a configuração e não reduz custos de combustível.
- [ ] Testar interrupção por dano, martelo, remoção, desconexão, save/load e morte do servidor.
- [ ] Garantir que nenhuma entrada desapareça ou seja duplicada em transições de estado.
- [ ] Verificar previsão idêntica ao resultado autoritativo do servidor em multiplayer.
- [ ] Corrigir e validar a configuração de sobras em todas as rotas de interrupção e colheita.

## 5. Livro metalúrgico

- [ ] Criar/terminar um livro de consulta de metalurgia com receitas, materiais, requisitos, outputs, tempos e etapas.
- [ ] O livro é informativo: não substitui a forja, bancada ou estação necessária.
- [ ] Não conceder desbloqueios, receitas gratuitas ou fabricação remota por consultar o livro.
- [ ] Exibir alternativas e requisitos sem prometer resultado determinístico quando a mistura for ambígua.
- [x] Auditar o craftbook atual: ele é um prototyper portátil e não pode ser reutilizado como livro informativo.
- [x] Pesquisar APIs vanilla `book`/`simplebook`: callbacks de leitura não fornecem catálogo multi-página; a referência precisará de UI própria e somente leitura.
- [~] Documentar arquitetura do livro e pontos em aberto das bancadas em `docs/design/METALLURGY_REFERENCE_BOOK_AND_STATIONS.md`; implementação e validação pendentes.
- [ ] Garantir textos/localização e interface legíveis em PT-BR e inglês, seguindo a estrutura existente.

## 6. Bancadas, fabricação e progressão

- [x] Existe prefab `warworkbench` e uma estação/tab de fabricação de metal no código.
- [x] Existe migração de receitas para o craftbook com proteção para preservar ingredientes de outros mods.
- [~] Inventário inicial encontrou `warworkbench` (prototyper ALCHEMY_ONE), `craftbook` (CRAFTSBOOK_ONE) e aba “The Forge Event”; receitas de armas ainda precisam de matriz de estação/tech e comparação com v2.9.3 antes de mover.
- [ ] Auditar a lista completa de receitas que devem sair da máquina de ciências e ir para a bancada correta.
- [ ] Manter a bancada de armas e criar/terminar a bancada de guerra para equipamentos metálicos, sem duplicar receitas.
- [ ] Garantir que a progressão de tecnologia, materiais e estações continue coerente.
- [ ] Confirmar custos e requisitos originais das receitas e o comportamento com receitas removidas/alteradas por outros mods.
- [ ] Testar construção, colocação, funcionamento, animações, destruição e drops das estações.

## 7. Armazenamento existente e balanceamento

- [x] O mod já possui duas estruturas de armazenamento próprias: `marble_chest` e `cold_safe` (geladeira).
- [x] `metal_storage_chest` permanece registrado somente para compatibilidade com saves antigos; não deve receber receita nova nem ser apresentado como recurso novo.
- [ ] Auditar a capacidade real, comportamento de preservação, widget, tags, custo de construção, tier de tecnologia e utilidade de `marble_chest` e `cold_safe`.
- [ ] Reequilibrar os custos de fabricação dessas duas estruturas de acordo com o que cada uma oferece, comparando com baú e geladeira vanilla e com o acesso aos materiais na progressão.
- [ ] Testar construção, colocação, funcionamento, animações, destruição, devolução de conteúdo e save/load.
- [ ] Não criar outro baú metalúrgico, não duplicar funções de armazenamento e não implementar consulta global/depósitos centralizados nesta atualização.
- [ ] Integrações passivas com containers de outros mods continuam permitidas somente quando necessárias à compatibilidade; nunca editar os outros mods.

**Decisão do usuário (2026-11-12):** descartar a criação de um baú metalúrgico novo. O trabalho de armazenamento limita-se ao balanceamento do baú e da geladeira que já existem no mod. A estrutura legada `metal_storage_chest` não deve ganhar receita nova.

## 8. Configurações

- [x] Existe módulo central `mam/config.lua` e opções para lote, limite, tempo, sobras, previsão, overrides de receitas e drops.
- [ ] Auditar todos os consumidores de cada opção exposta; a validação de valores do módulo central foi concluída em PR #8, mas a auditoria de uso funcional ainda está em aberto.
- [ ] Remover ou não expor opções sem implementação; nunca deixar controles placebo.
- [x] Não existe opção para um baú metalúrgico novo; esse recurso foi descartado por decisão do usuário. O foco é balancear `marble_chest` e `cold_safe`.
- [x] Não adicionar configurações para baú novo, consulta centralizada ou automação de depósitos nesta atualização.
- [ ] Garantir que defaults preservem a experiência original quando a opção estiver desligada.
- [x] Validar no módulo central os tipos, enums permitidos, limites e fallback para valores ausentes/inválidos; harness direto com 103 verificações em PR #8.
- [~] Validar transmissão real das configurações entre servidor e cliente e mensagens de configuração; overrides foram testados isoladamente, mas host/cliente real continua pendente.
- [ ] Agrupar opções por tema, com explicações claras e consistentes em PT-BR/inglês.

## 9. Compatibilidade com Uncompromising Mode Beta

- [x] Existe proteção de receitas que evita substituir balanceamento de outros mods no modo seguro.
- [x] Drops adicionais têm modo aditivo como padrão; hounds têm opção Auto para ceder ao UM.
- [ ] Auditar todos os pontos de integração: receitas, tags, loot, prefabs, containers, actions, tech trees, UI, física e hooks de jogador.
- [ ] Verificar versões atuais do UM Beta usadas pelo jogador antes de afirmar compatibilidade.
- [ ] Testar receitas e loot lado a lado com UM Beta habilitado, sem editar o código do UM.
- [ ] Testar os principais mods de armazenamento/inventário e APIs do conjunto do usuário.
- [ ] Investigar separadamente a falha de colisão relatada com Woodie; não atribuir causa ao Metals and More sem reprodução.
- [ ] Registrar incompatibilidades confirmadas e soluções implementadas do lado do Metals and More.

## 10. Pesquisa e referências

- [ ] Pesquisar mods de DST e outros jogos com boas soluções de mineração, metalurgia, fabricação, forjas, armazenamento, transporte e interfaces.
- [ ] Registrar fonte, versão, mecânica observada e o que pode ser adaptado.
- [ ] Usar referências como inspiração técnica, sem copiar código/assets protegidos nem alterar a identidade do Metals and More.
- [ ] Comparar soluções com o pedido original e o equilíbrio de Don't Starve Together antes de implementar.

## 11. Testes e qualidade

- [x] Há relatório de simulação da fundição e testes de matriz de receitas/consumo documentados.
- [x] Auditoria de save/load e ciclo de vida no componente real da forja: harness Lua 5.1 com 22/22 assertions aprovadas; validação no motor DST ainda pendente.
- [x] Há relatório estático e harness de prefab para o primeiro baú metalúrgico (PR #5); o harness passa em ambiente com stubs, mas ainda não testa o motor DST.
- [x] Há auditoria de Rewrite e comparação entry-by-entry das 18 loot tables, com harness runtime integrado pelo PR #16.
- [x] Harness isolado da decisão Auto/Always/UM passou 9 cenários; parsing dos arquivos completos e teste real no jogo continuam pendentes.
- [ ] Executar análise sintática de todos os Lua com Lua 5.1/ambiente compatível.
- [ ] Testar carregamento dos módulos e referências a globals/APIs do DST com stubs e/ou scripts do jogo.
- [ ] Testar todas as receitas, estações, itens, estruturas, criaturas e materiais.
- [ ] Testar lote, previsão, custo, combustível, tempo, sobras, colheita e destruição da forja.
- [ ] Testar livro, configurações, drops e armazenamento.
- [ ] Testar save/load, migração de estado, host/cliente, multiplayer e desconexão.
- [ ] Testar com Uncompromising Mode Beta e conjunto de mods do mundo `mundo de testes de mod`.
- [ ] Separar resultados de testes unitários, harness, estáticos e testes reais dentro do jogo.
- [ ] Registrar logs, reprodução, correção, regressão e limitações em relatórios versionados.

## 12. Entrega e documentação

- [ ] Manter este plano mestre atualizado a cada etapa.
- [ ] Manter changelog com mudanças funcionais, correções, opções e compatibilidade.
- [x] Criar arte vetorial original para o banner e ícone do Metals and More Reforged; não reutiliza a arte legada. A conversão do ícone para KTEX ainda está pendente.
- [ ] Entregar relatório final com o que foi restaurado, corrigido, adicionado e testado.
- [ ] Listar limitações conhecidas e testes que ainda dependem do computador/jogo do usuário.
- [ ] Não declarar a atualização pronta enquanto funcionalidades essenciais e testes críticos estiverem pendentes.

## Próxima sequência de execução

1. Concluir auditoria da fundição e da previsão, incluindo ciclo de vida e save/load.
2. Validar em jogo a auditoria de mineração/drops e registrar matriz por fonte/configuração, incluindo UM Beta.
3. Validar craftbook, bancada de guerra e progressão.
4. Implementar as rotas de fabricação com ferramenta obrigatória (machado e cinzel) e validar autoridade do servidor.
5. Completar desmontagem de materiais, livro informativo e matriz de bancadas sem desbloqueio/fabricação remota.
6. Auditar e reequilibrar as receitas vanilla alteradas e os custos do `marble_chest`/`cold_safe`, comparando progressão vanilla e UM Beta.
7. Fazer somente integrações externas que acrescentem valor real, com adaptadores isolados e testes de load order.
8. Completar localização, testes automatizados, multiplayer/save-load e validação no mundo de testes.
9. Finalizar documentação, changelog e pacote de teste; manter PR em draft até o usuário testar.

## Histórico de mudanças já integradas

- PR #1 — correções de consumo de nitre/moonglass/junk dust e drops completos do lote ao martelar a forja; integrado em `main` em 2026-11-07.
- PR #5 — sua implementação foi incorporada pelo PR #13 e o GitHub marcou o PR #5 como merged por ancestralidade. A versão integrada inclui o filtro ampliado para ingredientes e produtos metalúrgicos.
- PR #7 — fontes SVG originais para banner e ícone quadrado e documentação de procedência; o PR não contém PNG exportados, conversão KTEX nem substituição do ícone no jogo. Permanece aberto.
- PR #6 — branch original preservada e PR fechado como supersedido. Sua implementação foi transportada para PR #16, com testes runtime adicionais, e integrada em `b71d06f`.
- PR #8 — validação dos enums de configuração no getter, overrides sincronizados e setter; remoção das chaves internas ainda não implementadas; harness LuaTeX direto com 103 verificações. Integrado à main em `ad0ba90`.
- Commits anteriores — correção de `GLOBAL.net_string` e leitura de `mam_plan:value()`; teste dentro do jogo ainda pendente.
- PRs de documentação/correção de interrupção devem ser conferidos no GitHub antes de marcar como integrados; o estado do GitHub é a fonte da verdade.

## Referências técnicas pesquisadas para armazenamento

As referências abaixo são usadas para orientar arquitetura e testes, não para copiar código ou assets:

- **DST Storage Viewer** — agrega quantidades de itens de contêineres marcados por minisigns e sincroniza os dados do servidor para a interface do cliente via mod RPC. Referência: https://github.com/Syrnnik/DST-Storage-Mod
- **Container Finder** — faz a busca real no servidor, envia posições de contêineres aos clientes (não GUIDs de outra simulação), usa IDs de requisição para descartar respostas antigas e permite configurar raio e categorias de contêiner. Referência: https://github.com/dbilici/dst-container-finder
- **DST Container API** — documentação da configuração de widgets e `itemtestfn`, usada para conferir a forma de registrar filtros de contêiner. Referência: https://vietnd69.github.io/dst-api-webdocs/docs/game-scripts/containers
- **DST Container component** — documentação de slots, inserção/retirada, abertura/fechamento e estado do componente. Referência: https://vietnd69.github.io/dst-api-webdocs/docs/game-scripts/components/container

### Decisões arquiteturais derivadas da pesquisa

1. O servidor deve ser a fonte de verdade para inventário, quantidade, localização e qualquer retirada.
2. O cliente deve receber apenas dados de apresentação; nunca confiar em uma contagem enviada pelo cliente para consumir materiais.
3. Não usar GUIDs do servidor como identificadores de entidades no cliente. Para destaque visual, enviar posições e resolver localmente; para operações, validar novamente a entidade no servidor.
4. Usar IDs de requisição para ignorar respostas atrasadas e evitar que uma busca antiga substitua uma busca mais recente.
5. Limitar a busca por raio e por tipos de contêiner suportados. A retirada futura precisa revalidar distância, acessibilidade, propriedade/permissão, quantidade disponível e espaço de destino no instante da operação.
6. Fazer primeiro consulta somente leitura; implementar retirada e integração com fabricação apenas depois de desenhar uma transação atômica no servidor que não possa duplicar nem perder itens.


## Registro de execução — 2026-11-07 (revalidação do repositório)

- `main` revalidada após as integrações em `b71d06f7b8c7c41844314944702e49a3d61455d5`; PRs #1, #2, #3, #4, #8, #9, #10, #11, #13, #14, #15 e #16 estão integrados.
- PR #1 foi integrado à `main`. Também estão integrados #2, #3, #4, #8, #9, #10, #11, #13, #14, #15 e #16. O PR #5 foi incorporado pelo #13; a implementação do #6 foi carregada pelo #16 e o #6 original foi fechado como supersedido. Apenas o PR #7 permanece aberto para finalizar PNG/KTEX e trocar a arte efetiva.
- Branches observadas incluem `main`, `docs/complete-metals-more-roadmap`, `fix/smelter-interruption-leftovers`, `test/smelting-module-harness`, `fix/allow-ambiguous-smelting` e `fix/smelter-server-stack-setting`, além das branches dos outros sistemas.
- Busca de issues abertas não retornou issues. O status combinado de `main` não reportou checks; a consulta de workflow runs para esse commit também retornou lista vazia. Isso significa “nenhum check reportado”, não aprovação de CI.
- A auditoria da matriz continua documentando as 18 receitas. O PR #9 agora carrega diretamente `smelting.lua` e `smelting_products.lua`; seu harness expandido executou 75 assertions com Lua 5.1: 75 aprovadas, 0 falhas.
- O módulo real `smelting.lua` já possui harness versionado com stubs mínimos. A execução validou consumo, sobras, receitas mistas, pré-requisitos, nitre, gemas, limites e previsão com configuração do servidor; isso valida a lógica isolada, não a integração no motor DST.
- Nenhuma alteração de gameplay, balanceamento, API do DST ou outro mod foi feita nesta execução. A auditoria do algoritmo real de consumo/lote continua sendo a próxima tarefa técnica; os testes in-game, multiplayer, save/load real e UM Beta continuam pendentes.


## Registro de execução — 2026-11-07 (continuação: PRs #9–#11)

- `main` revalidada no commit `380cd6cbf1da6bd02fe214ab362978fd54d61378`. A atualização recente da Lovable apenas registrou no `roadmap.md` a divisão combinada de trabalho; nenhuma alteração de gameplay da Lovable foi encontrada nessa atualização.
- PR #9 — harness versionado que carrega os módulos reais `smelting.lua` e `smelting_products.lua`; 81/81 assertions aprovadas no snapshot integrado. Integrado em `98b280e`.
- PR #10 — corrige previsão cliente de pilhas, cargas ambíguas e receitas externas sem custo/peso declarado. CI no head final `0a73cf7`: aprovado, incluindo 14 assertions de previsão e regressão de peso. Integrado em `9c30f0b`; testes dentro do DST/multiplayer continuam pendentes.
- PR #11 — sincroniza `acceptsstacks` com `mam_batch` do servidor e atualiza o widget quando o netvar chega depois do setup inicial. Integrado em `19fe9c6`; o teste de 16 assertions foi executado novamente pelo workflow completo do PR #13, junto aos demais harnesses. Ordem real de netvar e multiplayer continuam pendentes.
- PRs #3, #9, #10 e #11 foram integrados, respectivamente, em `708e0ea`, `98b280e`, `9c30f0b` e `19fe9c6`. A branch temporária de validação integrada passou 135/135 assertions. Depois da integração, o workflow completo do PR #13 também passou no head exato `3ad2b9e`, executando os harnesses disponíveis da main combinada, incluindo o teste de 16 assertions da configuração do baú da forja. Esses resultados não substituem testes dentro do DST.
- A inspeção de API confirma que o DST configura `acceptsstacks` tanto no componente do servidor quanto na réplica do cliente; o caminho de widget setup do cliente precisa ser validado no jogo para confirmar o instante de entrega do netvar.
- Nenhum teste in-game, multiplayer real, save/load real ou compatibilidade com UM Beta foi executado nesta etapa. Essas validações permanecem pendentes no “mundo de testes de mod”.
- A próxima etapa é a validação no mundo de testes do DST: fundição em lote, consumo/retorno de sobras, interrupção, martelamento, save/reload e multiplayer host/cliente. Não marcar compatibilidade integral apenas com os harnesses isolados.


### Nota de auditoria — previsão de pilhas no cliente

A revisão da API DST confirmou que o tamanho de pilhas é sincronizado ao cliente pela réplica `stackable`. O antigo caminho em `MAMForecast.container_items` consultava somente `item.components.stackable`, que é o componente autoritativo do servidor; isso podia reduzir uma pilha inteira a uma unidade na previsão do cliente. A correção está no PR #10 e usa `item.replica.stackable`, mantendo fallback para chamadas no servidor. A confirmação final depende do teste com o cliente real no mundo de testes.


### Nota de auditoria — sincronização tardia do widget

O PR #11 foi ampliado para cobrir uma corrida possível entre o primeiro `WidgetSetup` da réplica e a chegada da string `mam_plan`. O cliente escuta `mamplandirty` e só refaz `WidgetSetup` quando o valor `mam_batch` recebido difere do atual `acceptsstacks`; mudanças apenas de fase/resultado não devem reconfigurar o widget. A validação do evento e da ordem real de replicação ainda exige uma sessão host/cliente.


### Sincronização das branches de PR — 2026-11-07 (BRT)

- PRs #2, #3, #5, #6, #7 e #8 receberam merge commits normais da `main` atual (`380cd6cbf1da6bd02fe214ab362978fd54d61378`) para eliminar a divergência de cinco commits. As alterações de cada PR foram preservadas; nenhum histórico foi reescrito e nenhum PR foi integrado.
- PR #4 também contém a `main` atual como ancestral após sincronização da branch de documentação.
- Revalidação posterior: PRs #2, #3, #4, #9, #10, #11, #13, #14, #15 e #16 foram integrados. PR #5 foi incorporado pelo #13. PR #6 foi fechado como supersedido após o código ser transportado e integrado pelo #16. PR #7 continua aberto; a arte SVG não substitui ainda o ícone KTEX. Não assumir que branches antigas estão sincronizadas: comparar cada PR com a main atual antes de qualquer integração.
- Não foram encontrados workflow runs nem status checks para os heads verificados. Isso continua significando ausência de CI reportado, não aprovação automática.


### Continuação — cobertura direta do ciclo de vida da forja

- PR #3 foi ampliado com `dst-mods/tests/smelter_component_lifecycle_test.lua`: harness que carrega o componente real `scripts/components/smelter.lua` e substitui apenas o planejador, configuração/log e APIs de entidade/contêiner do DST por stubs.
- O novo harness contém 22 assertions para consumo exato de pilhas (parcial e total), recusa de plano inválido sem consumir carga, as duas políticas de sobras ao interromper, retomada de save com tempo positivo, conclusão expirada adiada, precedência do estado pronto para colher e reset de save sem produto.
- O teste é novo e foi revisado estaticamente, mas ainda não foi executado com LuaTeX. A execução do callback adiado em stub não comprova a ordem real de callbacks do sistema de save do DST.
- PR #3 foi integrado em `708e0ea`. O harness do componente real passou 22/22 assertions no GitHub Actions; a execução in-game do ciclo save/load continua pendente.

## 13. [HISTÓRICO — SUPERSEDIDO EM 2026-11-30] Automação metalúrgica e fabricação metálica — requisito de 2026-11-08

### Papel do baú metalúrgico
- O baú de minérios/armazenamento metalúrgico é uma infraestrutura de abastecimento e organização para a automação futura da forja, não apenas um contêiner de conveniência.
- Manter filtros para todos os ingredientes e produtos registrados pela metalurgia. A integração futura com fabricação deve consumir itens reais do servidor e reservar/retirar materiais atomicamente.

### Integração com coletor/robô vanilla do DST
- Planejar integração nativa entre a forja do Metals and More e o robô/coletor padrão citado pelo usuário, quando esse mecanismo estiver ativo no mundo.
- Antes de codificar, identificar o prefab, componente, eventos e API vanilla exatos. Não presumir o nome nem simular um robô novo se o pedido é integração com um sistema padrão existente.
- A integração deve ser opcional/segura quando o mecanismo vanilla não estiver presente, e funcionar sem dependência externa quando o recurso estiver desativado.
- A forja deve continuar autoritativa no servidor; validar alcance, propriedade, permissões, capacidade, combustível/tempo, estado da máquina e disponibilidade de materiais. Prevenir duplicação, perda, consumo repetido e produção gratuita.

### Receitas individuais de itens metálicos
- Inventariar os itens metálicos vanilla e do Metals and More que existirem no jogo, incluindo minério, poeira, fragmentos, lingotes, ligas, componentes e equipamentos metálicos.
- Para cada item elegível, avaliar receita individual na bancada do Metals and More, com custo, estação, tecnologia e progressão próprios, justos e balanceados.
- Não duplicar receitas existentes sem motivo, não transformar a bancada em conversor universal e não substituir a forja quando o processamento metalúrgico for a etapa correta.
- Criar uma matriz de item → receita atual → estação atual → estação pretendida → custo original → custo proposto → justificativa/balanceamento antes de alterar receitas.

### Dependências e ordem
1. Estabilizar a forja, previsão, consumo, interrupção e save/load.
2. Validar o baú e o filtro de ingredientes/produtos no jogo.
3. Inventariar itens metálicos e revisar bancada de armas/bancada de guerra; definir receitas individualizadas.
4. Identificar e testar o mecanismo vanilla do coletor/robô.
5. Projetar abastecimento e retirada atômicos entre baú, forja e coletor; implementar em etapas pequenas.
6. Validar host/cliente, multiplayer, desconexão, save/load e compatibilidade com UM Beta.

Essa adição complementa o plano original; não autoriza pular as etapas de estabilidade, balanceamento e testes.

## 14. [HISTÓRICO — SUPERSEDIDO EM 2026-11-30] Integração nativa com os robôs coletores vanilla — arquitetura 2026-11-08

- O alvo primário é o W.O.B.O.T. (`storage_robot`); considerar também o W.I.N.bot (`winona_storage_robot`). Ambos usam a tag `storagerobot`, mas têm sistemas de energia diferentes.
- O comportamento vanilla foi verificado em `storage_robot.lua` e `storage_robot_common.lua`: o robô só guarda em contêineres `chest`/`pack` compatíveis que já contenham pelo menos uma unidade do mesmo prefab, tenham espaço, estejam em ponto passável e na mesma plataforma. O robô executa ações vanilla PICKUP/STORE e consome seu próprio combustível.
- O baú metálico integrado é compatível como destino se mantiver o tipo `chest`, a tag `_container` do componente e não receber tags vanilla de exclusão. O jogador precisa semear cada prefab que deseja que o robô recolha; não criar itens-semente gratuitamente.
- O robô não alimenta diretamente um container de cooker. Fluxo planejado: robô coleta no chão → baú metálico recebe → forja consulta/consome materiais do baú → produto retorna ao baú ou fica em saída segura quando cheio.
- A forja só deve iniciar lotes automáticos com um `storagerobot` ativo/operacional na área configurada; identificar estado de energia/atividade por variante. Sem robô, manter a forja manual.
- Usar a previsão e o plano de consumo existentes; retirar materiais atomicamente no servidor, devolver em falha e impedir que dois lotes reservem a mesma pilha. Não patchar prefabs vanilla nem substituir funções globais.
- Especificação completa, regras de compatibilidade e testes obrigatórios: `docs/design/WOBOT_METALLURGY_AUTOMATION.md`.


## 15. Execução do modo Rewrite — PR #16 integrado em 2026-11-08

- O PR #16 transportou para uma branch baseada na main atual as alterações de Rewrite originalmente preparadas no PR #6, preservando a branch original e evitando integrar código a partir de uma base antiga.
- O harness `dst-mods/tests/loot_rewrite_runtime_test.lua` carrega os módulos reais `mam/loot_guard.lua`, as declarações de `initialise/modded_drops.lua` e o arquivo real `scripts/prefabs/newrocks.lua` com stubs mínimos de registro do DST.
- O teste cobre 18 tabelas vanilla de Rewrite, gates por fonte, normalização, exceções de árvore de mármore/tubarão, Auto/Always de hounds com UM, master switch e autoridade do servidor.
- GitHub Actions no head `f05d7b7` passou: parsing Lua 5.1 de todos os arquivos do mod e suíte completa de regressão, incluindo o novo harness.
- Isso é um teste runtime de Lua com stubs, não uma sessão real do DST. Worldgen, loot real, UM Beta, multiplayer e balanceamento em mundo continuam pendentes.
- O PR #6 original foi fechado como supersedido; sua branch e commits permanecem preservados. O PR #16 está integrado em `b71d06f`.


## 16. Desconstrução reversível de materiais metalúrgicos — 2026-11-08

- Requisito confirmado pelo usuário: permitir recuperar um estágio anterior desconstruindo um material superior, como qualidade de vida para corrigir excesso de produção/erros de cálculo. O avanço para o estágio seguinte continua exclusivo da forja.
- A auditoria de `smelting.lua`, `smelting_products.lua`, `metal_dusts.lua` e `metals.lua` identificou cadeias candidatas para cobre, ferro e ouro e receitas compostas de bronze, vidro lunar e adamantium.
- O documento `docs/design/METAL_MATERIAL_DECONSTRUCTION.md` registra os valores de tags atuais e retornos canônicos candidatos. As quantidades são derivadas das receitas atuais, não estão implementadas.
- Como a forja aceita entradas por tags, não é possível reconstruir o prefab exato originalmente consumido. A proposta usa componentes canônicos por produto e exige regra explícita por prefab.
- Recomendação: desconstrução na `warworkbench` (`ALCHEMY_ONE`), mantendo a forja como única rota de avanço. A estação recomendada foi implementada como War Bench (`ALCHEMY_ONE`) no build 2.9.6; a ação exige proximidade da bancada.
- Implementação deve ser transação atômica no servidor, falhar sem consumo quando não houver espaço para todos os retornos e impedir duplicação, retorno parcial ou bypass da progressão.
- Estado: implementação no build 2.9.6, aguardando validação in-game.


## Registro de execução — 2026-11-12 (build de teste 2.9.5)

- A branch de teste do PR #50 foi atualizada e revalidada no head `b26c078d31722dca770242aa974971ea169f7328`; `main` permanece inalterada.
- Uma falha do CI em `forge_visual_preview_test.lua` era causada pelo stub do teste armazenar `Vector3` dentro de uma tabela numérica, ao contrário da semântica de `Widget:SetPosition(Vector3)` do DST. O stub foi corrigido para preservar o objeto Vector3; não foi necessário alterar a posição da prévia no código do mod.
- CI do head exato: workflow principal **success**, stategraph wrapper **success**, minimap contract **success**.
- Cobertura registrada: planejador de fundição 270/270; previsão 14/14; ciclo de vida da forja 77/77; destruição/colheita 23/23; configuração de pilhas 16/16; migração de gold_ore 16/16; retry de receitas 10/10; simulador integrado da forja 15/15; contratos de habilidades 19/19; testes de wrappers de armas/combate, loot Rewrite, UI/containers, assets e pacote também passaram.
- Pacote de teste produzido pelo workflow: `metals-and-more-reforged-2.9.5.zip`, 6.519.028 bytes. SHA-256: `e72e1e66d6a6f2a4c3e56126105d2ee267d2a2e4e598aa47156eea9dc24ce414`. Artefato do workflow: https://github.com/andrewrodrigo2003-create/don-t-starve-mod-revival/actions/runs/43274625559/artifacts/13969597340 (retenção de 14 dias).
- O PR #50 continua aberto e em draft; não houve merge, publicação na Oficina nem alteração de outros mods.
- Durante a etapa intermediária 2.9.5, a receita do `metal_storage_chest` foi reativada temporariamente; na atualização 2.9.6, por decisão do usuário, a receita/opção foram removidas. O prefab/widget permanecem apenas para saves antigos.
- Limite importante: os resultados são CI, Lua 5.1 e harnesses/simuladores determinísticos. Ainda não são testes no motor DST, multiplayer real, save migration real ou validação do Uncompromising Mode Public Beta.
- A atualização 2.9.5 inclui segurança transacional da forja, retry de devoluções, proteção da migração de gold_ore, retry de aplicação de receitas, prévia visual de fundição, wrappers de combate/stategraph e otimização do minimapa. A mecânica global antiga de arremesso de Lucy continua removida; armas corpo a corpo/AOE e machado normal permanecem.
- Funcionalidades essenciais ainda não concluídas no plano mestre: livro metalúrgico somente leitura; desconstrução reversível (a estação recomendada é warworkbench, mas ainda não confirmada); matriz final de receitas/estações; consulta segura de depósitos; automação W.O.B.O.T./W.I.N.bot; conversão KTEX do ícone; matriz de compatibilidade UM Beta + conjunto de mods do usuário. Não marcar o pedido inteiro como concluído.
- Próxima validação local: instalar uma única cópia do build de teste, testar a forja e as armas no mundo `mundo de testes de mod`, depois testar com UM Beta e mods de armazenamento/fornalhas. Preservar Hydrated/Dehydrated e Better Lucy.


### Auditoria adicional — Uncompromising Mode Public Beta 6.0.3.9 (2026-11-12)

- A branch correta para o beta público foi identificada como `utw-beta`, versão `6.0.3.9`, commit observado `fc09a5924fbb096a4dcb3582e22907b9c94a73ca`. Não confundir com a branch `live` (1.5.4.6).
- Revalidados os conflitos conhecidos: UM escreve diretamente `AllRecipes.glasscutter.ingredients` quando `celestialitems_revert` está ativo; MAM usa assinatura vanilla e guarda de receita para ceder quando outro mod alterou o conteúdo.
- Hounds elementais: UM define `hound_fire`/`hound_cold` em `AddSimPostInit` com gemas a 0.3; MAM `Auto` detecta `GLOBAL.UMCommonFns` e pula os fragmentos próprios. `Always` é uma escolha explícita que pode somar materiais.
- Shark: UM adiciona `rockjawleather`; MAM adiciona `sharkscale` por `AddChanceLoot`, sem substituir o wrapper `DropLoot` do UM.
- Containers: UM tem `um_scrapper` e amplia o componente vanilla; o baú MAM usa prefab/widget/tags próprios e não substitui os parâmetros globais de containers.
- Criado relatório detalhado em `docs/compatibility/UNCOMPROMISING_MODE_PUBLIC_BETA_6.0.3.9_AUDIT_2026-11-12.md`. A referência no comentário de `recipe_guard.lua` foi atualizada de 6.0.3.8 para 6.0.3.9.
- Isto é auditoria de código, não teste de integração in-game. Testar no mundo local: recipes (celestialitems_revert), hounds em Auto, shark, baú, forja, depois mods de fornalha/armazenamento e conjunto completo.


### Validação final do build de teste 2.9.5 — 2026-11-12

- Head testado: `594c6ace575e9bc9b0c45026b9fb01b326eeb9c1`; workflow principal, StateGraph wrapper e minimap contract concluíram **success**.
- Suítes: planejador de fundição 270/270; previsão 14/14; ciclo de vida da forja 77/77; configurações de pilha 16/16; destruição/colheita 23 checks; migração de `gold_ore` 16 contracts; retry de receitas 10 contracts; baú (opção, receita, prefab, widget e filtro) passou; loot runtime (Rewrite, UM Auto/Always, normalização e 18 gates) passou; habilidades de personagens 19/19; simulador integrado da forja 15/15; asset references e package content passaram; wrappers de armas, stategraph, UI e minimap passaram.
- A suíte de armas agora também proíbe regressão de `SetSpellFn` no arquivo de extensão de armas. O código mantém ataques melee/AOE, parry e habilidades das quatro armas da Forja, sem reintroduzir o antigo hook de projétil global.
- O primeiro teste do pacote após restaurar o baú falhou porque o contrato de empacotamento ainda exigia a remoção da opção antiga. O contrato foi corrigido para exigir a opção/receita; o head `594c6ace` passou e o ZIP foi gerado.
- Artefato instalável: [Metals and More Reforged 2.9.5 — teste](https://github.com/andrewrodrigo2003-create/don-t-starve-mod-revival/actions/runs/43275633835/artifacts/13971540102). Tamanho externo: 6.520.736 bytes. SHA-256 do artefato externo: `a8ef5513533ab41b119b1383d4ba85b926d15c61fc8b9450949f41436b45f377`. Expira em 2026-11-26.
- O pacote externo contém o ZIP instalável interno. A nota de teste local foi atualizada em `docs/testing/TEST_BUILD_2.9.5_2026-11-12.md`.
- O PR #50 permanece draft e sem merge. Os commits posteriores de documentação não alteram os arquivos runtime do pacote; a validação exata do código/testes foi feita no head indicado.


## 17. Atualização integrada 2.9.6 — 2026-11-12

- O usuário pediu remover o baú metalúrgico dedicado e implementar o restante do pedido de atualização do Qoder antes de um único teste local.
- Baú dedicado: opção `mam_metalschest` e receita removidas; prefab/widget mantidos exclusivamente para compatibilidade de saves antigos. A automação passa a usar containers comuns compatíveis.
- War Bench: migração de 25 receitas vanilla de ferramentas, equipamentos e estruturas metálicas para `ALCHEMY_ONE` + filtro `CRAFTING_STATION`, sem recriar Recipe e sem alterar ingredientes/metadata. Science progression mantém `researchlab`, `researchlab2` e `transistor` para evitar dependência circular. O guard reexecuta a migração após os post-inits dos outros mods.
- Livro de Metalurgia: prefab craftável na War Bench, usando `simplebook` e tela de consulta bilíngue. Páginas incluem a tabela ativa de fundição, cadeia de materiais, fontes, War Bench, desmontagem, automação e compatibilidade. Não é prototyper nem desbloqueia receitas.
- Desmontagem: ação contextual à direita perto da War Bench. Materiais usam retornos canônicos que correspondem às receitas de fundição; equipamentos usam `AllRecipes` ativo e `numtogive`, com escala pela durabilidade. Retorno padrão 75% por unidade esperada; Wilson 100% de todos os componentes, Winona 100% de metais não mágicos, Maxwell 100% de materiais sombrios. WX-78/Wickerbottom seguem 75% até haver especialidade aprovada. Inventário é pré-validado; um sorteio sem retorno ainda consome o item para impedir reroll exploit.
- Wilson: recuperação exata de 100% implementada. A transmutação separada entre materiais continua pendente, pois não existe matriz/ratio definido; não inventar conversões que possam gerar lucro.
- Robôs: nova opção `mam_robot_smelting`, default Off. Com W.O.B.O.T. abastecido ou W.I.N.bot implantado/ativo, a forja puxa ingredientes registrados de containers compatíveis próximos, usando o planejador normal, e deposita o produto no armazenamento compatível mais próximo. Se não houver espaço, mantém o produto pronto para retirada manual. Não varre inventários de jogadores nem storage portátil.
- Ícone: source SVG; workflow rasteriza PNG 256px via `rsvg-convert`, constrói KTools `ktech` em commit fixo e gera `modicon.tex` no pacote. Atlas usa coordenadas de textura completas.
- Documentação: `docs/design/INTEGRATED_METALLURGY_SYSTEM_2.9.6.md` e `docs/testing/TEST_BUILD_2.9.6_2026-11-12.md`.
- Testes novos: desmontagem (taxas, composição, durabilidade e receitas vivas), migração de estação, livro, automação, PNG/KTEX e conteúdo do pacote.
- Versão do mod alterada para 2.9.6. O build ainda depende de CI para validar compilação do KTools e de testes in-game para validar tela, ações, robôs, save/load, multiplayer e UM Beta.
- Nenhum merge, publicação na Oficina ou edição de Hydrated/Dehydrated/Better Lucy/UM foi feito.

## 17. Registro consolidado — build 2.9.6 (2026-11-12)

Este registro supersede as etapas antigas que ainda descreviam como pendentes o livro, a desmontagem, a migração de receitas e a automação. O status abaixo é o código presente na branch de teste 2.9.6; a certificação no motor DST continua pendente.

### Implementado no código da build
- Livro de Metalurgia de leitura, com tela própria multipágina; apresenta dados de fundição, cadeia de materiais, fontes, progressão, desmontagem, automação e compatibilidade. Ler o livro não desbloqueia nem fabrica receitas.
- Desmontagem por ação de inventário perto da War Bench, limitada a prefabs explicitamente suportados. A operação valida estação, posse do item e capacidade de saída antes do consumo; equipamento usa ingredientes da receita viva e escala o retorno pela durabilidade.
- Recuperação padrão de 75% por unidade de ingrediente em expectativa. Wilson recupera 100% dos ingredientes listados; Winona 100% de componentes metálicos não mágicos; Maxwell 100% de materiais de sombra. WX-78 e Wickerbottom permanecem na taxa padrão. Não há transmutação cruzada de Wilson nesta build.
- Migração de receitas selecionadas para o filtro da War Bench preservando ingredientes e metadados atuais; receitas vanilla protegidas cedem quando detectam alteração prévia de outro mod.
- Automação opcional da forja por W.O.B.O.T./W.I.N.bot, desativada por padrão. A automação usa apenas contêineres chest/pack compatíveis e ingredientes metalúrgicos registrados, com planejamento e retirada autoritativos no servidor; não varre inventários de jogadores nem armazenamento portátil.
- Conversão do ícone original para KTEX no pipeline de build.

### Baú metalúrgico
- A receita de criação e a opção de configuração do baú dedicado foram removidas. Novos jogadores não podem fabricar esse baú.
- O prefab, widget e filtro antigos permanecem apenas para carregar saves que já possuam a estrutura. Não desenvolver novas funções ou automação dependentes desse baú; a automação da forja usa contêineres compatíveis comuns.
- A consulta manual de depósitos não é uma funcionalidade independente nesta build; a busca de armazenamento existe apenas como parte do abastecimento/depósito da automação.

### Verificação e pendências
- A suíte automatizada cobre sintaxe Lua 5.1, regressões da forja, livro, desmontagem, migração de receitas, automação, assets e integridade do pacote.
- Os resultados de CI da build 2.9.6 devem ser conferidos pelo head mais recente da PR #50; execuções anteriores que falharam na conversão de imagem ou no teste de configuração não contam como aprovação.
- Ainda dependem de teste real: leitura e navegação do livro no cliente, interação de desmontagem, energia/estados dos dois robôs, host/cliente, multiplayer, save migration, UM Public Beta 6.0.3.9 e coleção completa de mods do usuário.
- O conjunto completo de 57 mods não está certificado. Não declarar compatibilidade total nem mover a PR para ready/merge antes do teste consolidado no mundo `mundo de testes de mod`.


### Validação CI e artefato 2.9.6 — 2026-11-12

- GitHub Actions: [run 43283223936](https://github.com/andrewrodrigo2003-create/don-t-starve-mod-revival/actions/runs/43283223936), conclusão `success`, head exato `ea57c9489c26113d807f63f60934f16b0172571a`.
- KTools `ktech` build + SVG rasterization + KTEX conversion: passou.
- Lua 5.1 parse dos arquivos MAM e do simulador: passou.
- Regressões: fundição 270/270; preview 14/14; ciclo de vida 77/77; configurações de pilha 16/16; destruição/colheita 23 checks; migração de gold_ore 16 contratos; retry de receitas 10 contratos; deconstruction; migração da War Bench; loot runtime; habilidades 19/19; integração da forja 15/15.
- Wiring do livro, automação de robôs, referências de assets e conteúdo do pacote instalável: passaram.
- Artefato: [metals-and-more-reforged-2.9.6](https://github.com/andrewrodrigo2003-create/don-t-starve-mod-revival/actions/runs/43283223936/artifacts/13974480896), 6.587.858 bytes, SHA-256 `9a0baedff6b894e80913cce9e88390896d08d1e92b8018a72acd64178a42c091`, expira em 26/11/2026.
- A validação in-game, multiplayer, save migration e a coleção completa de mods do usuário continuam pendentes. O PR #50 permanece draft, sem merge.


## 18. Clarificação do usuário — fabricação obrigatória com ferramenta (2026-11-12)

Esta decisão complementa a lista mestre e o mapa de atualizações/ideias; não substitui nenhum item anterior da atualização 2.9.7.

- **Tábuas:** desativar a receita/método vanilla padrão que está sendo substituído. Todos os personagens passam a fabricar tábuas pelo novo método com requisito de ferramenta. Qualquer machado válido do DST serve; o machado não é consumido como ingrediente e mantém o desgaste normal da ferramenta. A redução de custo já existente na habilidade vanilla de Woodie será verificada na fonte da versão ativa do DST e convertida em regra compartilhada por todos os sobreviventes. Não inventar valor e não editar Woodie - Better Skill Tree nem qualquer outro mod.
- **Pedra trabalhada / cutstone:** desativar o método vanilla padrão que está sendo substituído. Criar o novo item **Cinzel de Entalhe em Pedra**, reutilizável, sem consumo de durabilidade nem de pilha. O cinzel é requisito de ferramenta, não ingrediente consumido, e a regra vale para todos os personagens.
- **Validação:** servidor valida ferramenta real e funcional; usar componentes/tags estáveis, rejeitar ferramenta quebrada/inválida e falhar com segurança para ferramentas de terceiros não identificadas. Não aceitar pelo nome do prefab isoladamente.
- **Mesa de Serragem:** a alternativa já prevista no documento 2.9.7 permanece condicionada à verificação de um prefab e API reais de vanilla/UM. Ela não pode reativar o método vanilla desativado.
- **Escopo preservado:** permanecem ativos todos os demais itens do pedido anterior e do mapa de ideias: localização completa, desmontagem de todos os materiais, livro, bancadas, matriz de balanceamento madeira/pedra, adaptadores de compatibilidade, testes e demais tarefas do plano mestre. Esta clarificação corrige somente a interpretação da fabricação de tábuas e pedra.


## 19. Clarificação do usuário — configurações granulares e independentes (2026-11-12)

As integrações e alterações devem ser configuráveis pelo jogador no menor limite funcional coerente. Não usar um interruptor geral que desligue mecânicas sem relação entre si.

- **Receitas de outros mods:** a modificação/adaptação é permitida, mas possui opção própria para desativar somente essa integração. Desativada, o MAM não altera a receita ativa nem seus metadados.
- **Drops de outros mods:** possuem opção(ões) próprias, independentes das receitas. Desativadas, preservar os drops originais de terceiros, sem substituir suas loot tables.
- **Drops do Metals and More:** permitir regular separadamente fontes/categorias relevantes e parâmetros seguros, como chance e quantidade/faixa de quantidade. Definir padrão, limites e validação; impedir valores inválidos, duplicação de rolagens e farms/exploits não intencionais.
- **Fabricação própria do MAM:** regras de tábuas com machado, pedra trabalhada com cinzel reutilizável e eventual Mesa de Serragem verificada não podem depender da opção de integração com receitas de terceiros. São mecânicas próprias e independentes.
- **Separação mínima das áreas de configuração:** receitas próprias e substituições vanilla; requisitos de ferramenta; Mesa de Serragem; adaptadores de receitas de terceiros; adaptadores de drops de terceiros; drops próprios do MAM. Cada opção deve explicar exatamente o que altera e o que deixa intacto.
- Seguir a filosofia granular do Uncompromising Mode: permitir que o jogador mantenha apenas as integrações e mudanças de que gosta, sem desligar sistemas inteiros por acidente.
- Configuração autoritativa do servidor em multiplayer, estado consistente nos clientes, migração segura em saves existentes e comportamento previsível quando dependências/mods estiverem ausentes ou carregarem em ordem diferente.
- Criar testes combinatórios de configuração: desligar integração de receitas de terceiros não pode remover machado/cinzel obrigatórios; desligar integração de drops de terceiros não pode remover drops próprios do MAM; desligar uma fonte de drop não pode afetar outras fontes.

Esta clarificação amplia a personalização e não cancela nenhum item anterior da atualização nem do mapa mestre de ideias.


### 19.1 Implementação das configurações granulares (2026-11-12)

Na branch 2.9.7, as configurações abaixo já foram ligadas ao código:

- mam_third_party_recipe_integration: controla apenas a adaptação de receitas suportadas de terceiros; desligada, preserva a receita alterada por outro mod. Não controla mecânicas próprias do MAM.
- mam_allow_third_party_drop_overrides: opt-in separado para substituir tabelas de loot compartilhadas no modo Rewrite. Desligada (padrão), o modo Rewrite recua para drops aditivos e preserva tabelas compartilhadas.
- Chances independentes dos drops próprios do MAM: mam_drop_boulders_chance, mam_drop_stalagmites_chance, mam_drop_chess_chance, mam_drop_hounds_chance, mam_drop_marbletree_chance e mam_drop_shark_chance (25% a 150%).
- Quantidade de minério de ferro do arbusto de mármore: mam_drop_marbleshrub_quantity (desligado, original, dobro ou triplo).
- Interruptores por fonte de drop já existentes continuam separados; nenhuma dessas opções desliga as demais fontes.

Os testes de configuração e de runtime foram ampliados para verificar isolamento entre as opções, preservação de receitas de terceiros, fallback aditivo e escalonamento de chances. Isso não significa que toda a atualização esteja pronta: machado/cinzel obrigatórios, integração verificada da Mesa de Serragem e cobertura completa de adaptadores ainda precisam ser concluídos antes do pacote 2.9.7.

## 20. Continuidade da implementação 2.9.7 — 2026-11-13

### Estado remoto e CI
- PR #51 continua draft e aberta, sem merge ou publicação. HEAD de trabalho desta etapa: a2122113fc9dfc0c3e9f89a64d2f4f24083871af.
- No HEAD anterior a esta etapa, todos os seis checks consultados estavam success. As alterações novas de localização e desmontagem acionaram nova CI; a conclusão do HEAD acima deve ser consultada antes de considerar a etapa validada.
- Nenhum arquivo de Uncompromising Mode, Hydrated/Dehydrated, Better Lucy ou outro mod foi alterado.

### Livro e localização
- A tela do Guia de Metalurgia agora escolhe um único idioma por configuração: pt-BR ou inglês; títulos, páginas, requisitos, botões e paginação deixam de concatenar os dois idiomas.
- A página de desmontagem foi corrigida para refletir o comportamento real da branch 2.9.7: somente materiais explicitamente registrados, sem salvage de equipamentos.
- O texto da ação e o aviso de inventário cheio também seguem o idioma selecionado.
- Contratos Python adicionados para proteger a localização do guia e impedir que a descrição volte a prometer desmontagem de equipamentos.
- Isto cobre o guia e a ação de desmontagem, não conclui a localização de todos os textos, receitas, opções, notificações e itens do MAM.

### Desmontagem material-only
- A ação foi simplificada para consultar exclusivamente a allowlist de mam/deconstruction.lua; receitas de equipamento e durabilidade não podem ampliar a elegibilidade.
- A allowlist atual contém nove materiais: copper_ore, copper_ingot, iron_ore, iron_ingot, goldnugget, gold_ingot, bronze_ingot, moonglass_ingot e adamantium_ingot.
- O teste Lua agora confirma também a rejeição de poeiras-base, junk_dust, fragmentos de gemas e sharkscale enquanto não houver proveniência reversa segura.
- Esses itens não foram omitidos por esquecimento: poeiras são estágio-base; junk_dust é subproduto genérico sem composição única; gem shards e sharkscale são entradas/drops brutos sem uma etapa anterior demonstrada. Inventar retornos criaria conversões arbitrárias ou progressão para cima.
- A operação continua dependente de teste real de inventário, containers de overflow, multiplayer, save/load e interação com a War Bench. CI/harness não certificam o motor DST.

### Próxima sequência
1. Aguardar e conferir todos os checks do HEAD atual da PR #51.
2. Prosseguir com a auditoria da API de crafting cliente/servidor para requisitos de machado e cinzel; não ativar receitas até provar disponibilidade correta no menu e validação autoritativa.
3. Continuar a localização do restante do mod e a matriz de balanceamento por cadeia, sem alterar custos sem evidência.
4. Manter a PR em draft até o teste do usuário no mundo 'mundo de testes de mod'. Não gerar/publicar build 2.9.7 nem mesclar antes da validação in-game.
### CI final do HEAD 7eba31b — 2026-11-13
- Os seis checks do HEAD 7eba31b9c9f2c74c38d5dcedbe6ea6afdf66b857 concluíram success: localization-contract, stategraph-wrapper-contract, metals-and-more, minimap-contract, config-validation e segunda execução localization-contract.
- Workflow principal: https://github.com/andrewrodrigo2003-create/don-t-starve-mod-revival/actions/runs/43470401496. KTools/KTEX, parser Lua 5.1, harnesses disponíveis, wiring do livro/robôs, assets, conteúdo do pacote e upload passaram.
- Artefato automático: metals-and-more-reforged-2.9.6, 6.591.877 bytes, ID 14060670957, expira em 27/11/2026. Apesar de a branch mirar 2.9.7, o artefato ainda está rotulado 2.9.6; não tratar como release/candidato final 2.9.7.
- CI aprovada não substitui teste in-game. A PR #51 permanece draft e não mesclada; sem publicação na Oficina.

## Atualização de implementação — 2026-11-15

Esta seção descreve a proposta atual da PR #51; não substitui o histórico anterior nem declara release.

- Livro de Metalurgia: visual e ícone migrados de Maxwell para Cookbook; tag `bookcabinet_item`; continua informativo e sem desbloqueios.
- Histórico do livro: página com os três últimos resultados concluídos da forja mais próxima. O componente salva até três registros, replica via net string e evita duplicação em callbacks repetidos. Saves antigos carregam com histórico vazio. Se não houver forja próxima, a página informa que o jogador deve se aproximar.
- Prévia da forja: cabeçalho, placeholders, estados, detalhes e botão de ação usam `mam_language` (pt-BR/English). Nomes de itens continuam usando as strings localizadas do DST.
- Feedback de personagem: o jogador mais próximo fala ao concluir a fundição; o jogador que tenta iniciar um lote inválido ou quando há resultado pendente recebe mensagem localizada.
- Automação: opção desligada por padrão; usa W.O.B.O.T./W.I.N.bot ativos como habilitador e aceita qualquer container próximo compatível do tipo chest/pack, sem baú dedicado. O robô vanilla não é alterado. O antigo `metal_storage_chest` fica apenas para saves existentes.
- O fluxo de automação transfere ingredientes registrados de containers para a forja e devolve o produto ao container compatível mais próximo; sem espaço, mantém o produto na saída da forja.
- Testes de contrato/ciclo de vida/localização foram ampliados para livro, histórico, speech e containers genéricos. CI e validação in-game devem confirmar esta atualização antes de qualquer release.
- `modinfo.lua` permanece 2.9.6 enquanto a 2.9.7 é uma fundação de rework ainda não certificada. Não avançar versão antes de build final e teste no DST real.

### Limites ainda abertos

- Histórico é por forja e a página lê a forja mais próxima num raio de 25; não é um histórico global agregado de todas as forjas.
- A busca de armazenamento é por proximidade de 8 unidades e mesma plataforma; não existe seletor de baú preferido.
- Falta validar no DST real o comportamento dos netvars, o livro no cliente, fala do personagem, W.O.B.O.T., W.I.N.bot, baús modded, host/cliente, multiplayer e saves.
- Testes de harness/contrato não substituem testes no motor do jogo.


## Compatibilidade do sistema legado de armas — 2026-11-15

A auditoria encontrou que o antigo Forge Item Pack importava `scripts/mod_main.lua` incondicionalmente, instalando wrappers globais de combate e hooks de StateGraph mesmo com a opção de armas desativada. Esses wrappers têm divergências conhecidas com contratos vanilla (argumentos opcionais, retornos de dano especial e parâmetros de ataques em área).

A PR #51 introduz `legacy_forge_weapon_abilities`, desligado por padrão:
- desativa por padrão a importação de `scripts/mod_main.lua` e os wrappers globais de combate;
- deixa opt-in as alterações de StateGraph de `modded_mace.lua`, `modded_pithpikemove.lua` e o override de Bernie;
- só permite as receitas do Forge Item Pack quando a opção legada e `forge_weapons` estiverem habilitadas;
- mantém a metalurgia, a forja, os minérios, o livro e a automação independentes desse sistema;
- preserva os prefabs/configuração base do pacote para evitar quebrar saves que contenham itens antigos.

Esta é uma mitigação de compatibilidade baseada na auditoria estática, **não prova de que o conflito com Woodie Better Skill Tree foi causado por esses hooks**. O teste in-game com o mod de Woodie habilitado e o sistema legado desligado continua obrigatório. O usuário pode reativar as habilidades legadas manualmente se desejar.


## Continuidade 2.9.7 — auditoria quantitativa de crafting (2026-11-18)

- PR #66 draft: [inventário completo de custos e contratos](https://github.com/andrewrodrigo2003-create/don-t-starve-mod-revival/pull/66), empilhada sobre #65 → #63 → #60 → #51.
- Cobertura de código: 21 overrides vanilla, 25 receitas próprias MAM, 35 receitas movidas ao Craftbook e cinco receitas nativas com gate de ferramenta.
- Novo teste `tests/test_mam_crafting_balance_contract.py` compara assinaturas de ingredientes com a auditoria e está integrado ao workflow. Também verifica baseline de recipe guard, gates de ferramentas, interseção de tags ouro/metal e diferença lunar.
- Machado/cinzel já implementados na base; não reimplementar. A Mesa de Serragem permanece pendente até verificação real do prefab/API.
- Histórico da auditoria de 18/11: nenhum custo havia sido alterado. A continuidade PR #73 aplica Marble Suit 6+2+1, Forkstick 34 fixo e Don Harpoon 68/100; os demais atributos/custos seguem sem mudança até medição runtime.
- A contabilidade da forja confirma que 3 gold nuggets satisfazem simultaneamente gold=3 e metal=3; não contar como seis itens. A tag de saída do moonglass ingot foi corrigida para moon=1, igual ao moonrocknugget consumido.
- CI da PR #66: run #44349620694 aprovada. PR #73 CI #566 (44735195600) e #567 (44735226014) também aprovadas no HEAD atual.
- Sem teste in-game, multiplayer, save/load ou UM Beta; sem merge, release ou publicação Steam. Hydrated/Dehydrated, Better Lucy e terceiros permanecem intocados.

Fontes canônicas: `docs/design/FULL_CRAFTING_REWORK_2.9.7.md`, `docs/design/CRAFTING_BALANCE_AUDIT_2.9.7.md` e `docs/design/METAL_ITEM_CRAFTING_MATRIX.md`.

## Continuidade 2.9.7 — estação universal, equipamentos e economia lunar (2026-11-20)

- Linha de trabalho atual: [PR #73](https://github.com/andrewrodrigo2003-create/don-t-starve-mod-revival/pull/73), aberta em draft/mergeable sobre PR #72; branch `balance/mam-tier-equipment-lunar-economy-2026-11-20`, HEAD `de39435ba06e6d0c7f20f262ec2065fd8ad0e7fb`. PR #69 foi fechada sem merge como supersedida por #73.
- Mad Scientist Lab: a auditoria da fonte vanilla confirmou que o prefab usa `TUNING.PROTOTYPER_TREES.MADSCIENCE` e remove/recria o prototyper durante experimentos. A árvore agora recebe `ALCHEMY=1` mantendo `MADSCIENCE=1`; o laboratório realmente fornece `ALCHEMY_ONE` sem quebrar os experimentos vanilla.
- Marble Suit: custo ajustado para 6 marble + 2 rope + 1 iron_ingot; mantém os materiais base vanilla e acrescenta 3 iron-value. Continua em Alchemy One, pois é uma receita vanilla migrada. Jagged Armor permanece em War Workbench.
- Forkstick: dano fixo 34 (lança vanilla), sem rolagem 12–99. Don Harpoon: 68 dano/100 usos, alcance 12–14 e -20% movimento preservados.
- Jagged Armor: 1500 condição, 85% absorção, +10% movimento; 1765 de capacidade efetiva de absorção, cerca de 26% acima da Thulecite Suit (1400), mas com menor absorção por golpe e sem regen de sanidade. Receita premium mantida: 4 houndstooth + 3 gold ingots + 1 Marble Suit + 3 iron ingots.
- Adamantium: 3 nightmarefuel + 1 iron_ingot por barra; Night Armor e Dark Sword usam 2 barras cada (6 nightmarefuel + 2 iron_ingots), além de seus materiais básicos. Custo premium mantido para validação de economia.
- Moonglass: cada barra custa 2 moonglass + 1 moonrocknugget; o tag de saída moon foi corrigido de 2 para 1 para impedir superávit de contabilidade em receitas futuras. Astral Detector custa 2 barras + thulecite (4 moonglass + 2 moonrock + thulecite) e tem 10 usos; custo premium mantido por enquanto.
- O `archive_resonator_item` troca apenas o tech level TECH.LOST por ALCHEMY_ONE; a guard não altera nounlock/builder tags/estado de aprendizado, então não afirmar remoção da blueprint sem runtime. A desmontagem do `archive_resonator` foi alinhada para 1 moonglass_ingot + 1 thulecite; o martelo retorna 1 lingote (50% dos dois) + thulecite integral.
- Armazenamento: Marble Chest e Cold Safe têm 25 slots (2,78× vanilla); Cold Safe usa a tag fridge para preservação vanilla; Marble Chest não registra burnable/propagator, mas resistência a fogo depende de runtime.
- Referências: [Workshop original](https://steamcommunity.com/sharedfiles/filedetails/?id=2792388184), [Thulecite Suit/DST](https://dontstarve.wiki.gg/wiki/Thulecite_Suit/DST), [Night Armor/DST](https://dontstarve.wiki.gg/wiki/Night_Armor/DST), [Dark Sword/DST](https://dontstarve.wiki.gg/wiki/Dark_Sword/DST), [Astral Detector](https://dontstarve.wiki.gg/wiki/Astral_Detector), [Moon Glass](https://dontstarve.wiki.gg/wiki/Moon_Glass), [Moon Rock](https://dontstarve.wiki.gg/wiki/Moon_Rock), [Mad Science Lab prefab](https://raw.githubusercontent.com/vietnd69/dst-scripts/main/prefabs/madscience_lab.lua).
- Limites: CI está aprovada, mas nenhum teste no motor DST, multiplayer, save/load, UM Beta 6.0.4, água/umidade, fogo ou martelamento foi executado. PR #73 permanece draft; sem merge, release ou publicação Steam.
- Outros equipamentos auditados sem mudança de stats: Nox Helm 1250/85% +15% dano/+10% velocidade; Halberd 51/150, chop 7, -15% velocidade, -15 sanity/min e 2 hunger/chop; Scepter 32 dano, alcance 1,6, cane speed, luz raio 6 e fuel; Shears 17 dano, 500 usos, raio 4 e 1 uso por ação AREAPICK concluída. Shears e Nox são prioridades de medição em runtime.
- Pacote The Forge opcional: `legacy_forge_weapon_abilities` e `forge_weapons` permanecem false por padrão; dano base 20/25/30/30, especiais condicionais e durabilidade 0=infinita/configurável. A PR #73 corrige os quatro toggles individuais `*_DISABLE_RECIPE`, antes lidos mas não aplicados ao `AddRecipe2`.

## Estado atual da candidata 2.9.7 — 2026-11-30

- PR #51 permanece draft/open, base `main`, head `0ef4445412e4a4019763f3019db0a5847dd98610`; sem merge ou publicação.
- A remoção da automação abrange código do componente/prefab, configuração, polling, testes e a página correspondente do Livro de Metalurgia. O changelog diferencia o comportamento antigo da 2.9.6 do estado atual da candidata.
- Fundição em lotes, previsão, processamento manual, persistência e recuperação de lote permanecem ativos.
- O último ciclo de CI verificado antes desta atualização documental passou: workflow principal run `46412405316` e seis workflows paralelos; logs confirmam 270 testes do planner, 94 do lifecycle, 34 de desconstrução, contrato do livro e ausência de automação. Consultar o HEAD atual para o resultado desta revisão documental.
- O artefato `metals-and-more-reforged-2.9.7` foi gerado no run citado; o empacotamento não prova execução no motor DST.
- Crosswalk: HEADs das PRs #65–#67 e #70–#74 são ancestrais da PR #51; não reaplicar. A PR #68 tem cinco commits documentais exclusivos sobre transmutação universal; o resumo está no Cérebro Secundário.
- Próximas prioridades: revisar matriz de crafting/desconstrução e compatibilidade, depois preparar validação real da forja, livro, save/load, multiplayer e UM Beta. Não declarar L5 sem teste no jogo.
