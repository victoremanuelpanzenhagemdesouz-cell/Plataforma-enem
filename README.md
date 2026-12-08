# Prisma ENEM

Aplicação responsiva para organizar a prática do ENEM. A interface usa uma identidade configurável: navegação em ameixa profunda, fundo quente, cartões claros e cor de destaque escolhida pelo estudante. A navegação prioriza leitura rápida e cada área ganha um arranjo adequado à tarefa.

## Direção visual

- Brilliant e Khan Academy: prática como elemento central, feedback claro e progresso ligado a habilidades.
- Duolingo: encorajamento leve e revisão de erros, sem depender de placares ou estímulos constantes.
- Quizlet: revisão com foco no próprio cartão e ações de domínio simples.
- Notion: hierarquia tipográfica calma e espaço de trabalho sem decoração excessiva.
- Linear: navegação compacta, status visível, alinhamento consistente e densidade controlada.

Os sites serviram como inspiração de princípios, não como modelos para reprodução. O guia de aparência e semântica enviado também foi usado como referência de clareza, conteúdo específico e componentes com propósito.

## Executar

Abra `index.html` em um navegador. Para testar o service worker e a instalação PWA, sirva a pasta por HTTP(S), por exemplo com `npx serve .` dentro desta pasta. O app usa armazenamento local do navegador; limpe os dados em Configurações para reiniciar.

## O que funciona nesta versão

- Painel com histórico local, acertos, aproveitamento percentual e gráfico de atividade.
- Filtros e modos de estudo Livre, Recomendado e Misto.
- Seleção de alternativas, correção, registro de tentativas e histórico recente.
- Flashcards manuais com categorias, revisão e classificação simples.
- Estrutura de simulado com cronômetro, navegação e marcação para revisar.
- Escolha de quantidade, área, matéria e conteúdo opcional para estudos e simulados.
- Paletas prontas e seletor de cor principal personalizado nas configurações.
- Perfil local, tema, meta diária, tutorial em tour com destaque das ferramentas e configurações básicas.
- Layout responsivo, navegação móvel, tema escuro, manifesto e cache essencial do app.
- Estilo visual configurável aplicado em `custom-theme.css`, separado da folha-base.

## Dados e limitações importantes

Não há questão oficial cadastrada neste projeto. A questão apresentada é explicitamente demonstrativa e não representa prova/gabarito do INEP. O banco começa vazio; `supabase/schema.sql` cria a estrutura para importar dados que tenham sido verificados. O simulador ainda reutiliza conteúdo de demonstração e não deve ser usado como simulado oficial.

Autenticação Supabase, sincronização, recuperação de senha, atualização de e-mail e exclusão de conta ainda não estão conectadas. Nesta versão o progresso fica no `localStorage` e não acompanha o estudante entre dispositivos. O PWA possui cache básico da interface, sem suporte offline garantido a dados/questões. A base atual contém somente uma questão demonstrativa, então não repete esse exemplo para fingir que há mais questões disponíveis.

## Supabase

1. Crie um projeto Supabase.
2. Abra **SQL Editor → New query**, cole e execute `supabase/schema.sql`.
3. Na autenticação do Supabase, configure URL do site e URLs de redirecionamento para o endereço de hospedagem local/de produção.
4. Quando a integração de frontend for implementada, configure apenas `SUPABASE_URL` e a chave pública `SUPABASE_ANON_KEY` em variáveis de ambiente de build. Nunca use `service_role` no navegador.
5. Importe apenas questões cujo enunciado, alternativas e gabarito tenham sido conferidos em fonte oficial. Marque `verified = true` somente após a conferência; a política de leitura expõe ao usuário autenticado apenas questões verificadas.

O SQL cria tabelas para perfil, questões, tentativas, sessões/listas, flashcards e revisões, e dificuldades manuais, com RLS por usuário. A tabela `questions` é leitura para usuário autenticado, filtrada por `verified`; inserção deve ser feita por ferramenta administrativa confiável, nunca com chave secreta no cliente.

## Importação oficial

Não foi possível obter/verificar um conjunto de provas neste workspace sem acesso de rede e sem um dataset fornecido. O schema contém os campos para ano, dia, cor do caderno, área, conteúdo, habilidades, alternativas, gabarito e explicação. O filtro de ano saiu da interface, mas o ano continua no registro das questões para organização e análises futuras.

