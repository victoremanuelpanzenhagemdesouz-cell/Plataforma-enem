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

Sirva esta pasta por HTTP(S), por exemplo com `python -m http.server 8080` dentro desta pasta, e abra `http://localhost:8080`. Isso permite que o navegador consulte a ENEM API e habilita o service worker/PWA. O app usa armazenamento local do navegador; limpe os dados em Configurações para reiniciar.

## O que funciona nesta versão

- Painel com histórico local, acertos, aproveitamento percentual e gráfico de atividade.
- Questões e simulados carregados da ENEM API, com filtros por área e idioma (Inglês/Espanhol) e modos de estudo Livre, Recomendado e Misto.
- Seleção de alternativas, correção, registro de tentativas e histórico recente.
- Flashcards manuais com categorias, revisão e classificação simples.
- Estrutura de simulado com cronômetro, navegação e marcação para revisar.
- Escolha de quantidade e área; a fonte externa não informa matéria ou conteúdo específico.
- Paletas prontas e seletor de cor principal personalizado nas configurações.
- Perfil local, tema, meta diária, tutorial em tour com destaque das ferramentas e configurações básicas.
- Layout responsivo, navegação móvel, tema escuro, manifesto e cache essencial do app.
- Estilo visual configurável aplicado em `custom-theme.css`, separado da folha-base.

## Dados e limitações importantes

A prática e os simulados consultam a API comunitária `api.enem.dev` (edições atualmente listadas de 2009 a 2023). O projeto da API não é afiliado ao INEP/MEC; a plataforma não confere os gabaritos. A API classifica questões por área e idioma, mas não fornece matéria ou conteúdo detalhado. A questão demonstrativa local permanece separada e identificada.

Autenticação Supabase, sincronização, recuperação de senha, atualização de e-mail e exclusão de conta ainda não estão conectadas. Nesta versão o progresso fica no `localStorage` e não acompanha o estudante entre dispositivos. O PWA possui cache básico da interface, sem suporte offline garantido a dados/questões. Quando a API estiver indisponível, a aplicação avisa e oferece a questão demonstrativa local como alternativa claramente identificada; ela não é repetida para simular uma lista.

## Supabase

1. Crie um projeto Supabase.
2. Abra **SQL Editor → New query**, cole e execute `supabase/schema.sql`.
3. Na autenticação do Supabase, configure URL do site e URLs de redirecionamento para o endereço de hospedagem local/de produção.
4. Quando a integração de frontend for implementada, configure apenas `SUPABASE_URL` e a chave pública `SUPABASE_ANON_KEY` em variáveis de ambiente de build. Nunca use `service_role` no navegador.
5. Importe apenas questões cujo enunciado, alternativas e gabarito tenham sido conferidos em fonte oficial. Marque `verified = true` somente após a conferência; a política de leitura expõe ao usuário autenticado apenas questões verificadas.

O SQL cria tabelas para perfil, questões, tentativas, sessões/listas, flashcards e revisões, e dificuldades manuais, com RLS por usuário. A tabela `questions` é leitura para usuário autenticado, filtrada por `verified`; inserção deve ser feita por ferramenta administrativa confiável, nunca com chave secreta no cliente.

## Importação oficial

A aplicação usa a API pública da comunidade para carregar questões em tempo de uso. Para uma importação persistente no Supabase, o schema contém os campos para ano, dia, cor do caderno, área, conteúdo, habilidades, alternativas, gabarito e explicação; só marque `verified = true` após conferir enunciado e gabarito com a fonte oficial do INEP. O filtro de ano saiu da interface, mas o ano continua no registro das questões para organização e análises futuras.

