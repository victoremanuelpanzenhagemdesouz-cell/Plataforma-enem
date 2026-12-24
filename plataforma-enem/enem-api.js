(() => {
  const BASE = 'https://api.enem.dev/v1';
  let examsPromise;
  const questionPages = new Map();
  let lastUncachedRequestAt = 0;
  const areaCodes = {
    'Linguagens': 'linguagens',
    'Matemática': 'matematica',
    'Ciências da Natureza': 'ciencias-natureza',
    'Ciências Humanas': 'ciencias-humanas'
  };
  const unsupportedFilter = 'A ENEM API classifica questões por área, mas não informa matéria e conteúdo específico. Limpe esses filtros para continuar.';

  async function getJson(url) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 18000);
    try {
      const response = await fetch(url, { signal: controller.signal, headers: { Accept: 'application/json' } });
      if (!response.ok) {
        const payload = await response.json().catch(() => null);
        const detail = payload?.error?.message || payload?.error?.detail || payload?.message || '';
        const error = new Error(response.status === 429
          ? `A API está recebendo muitas consultas. Aguarde e tente novamente.${detail ? ` ${detail}` : ''}`
          : `A ENEM API respondeu com erro (${response.status}).${detail ? ` ${detail}` : ''}`);
        error.status = response.status;
        throw error;
      }
      return await response.json();
    } catch (error) {
      if (error.name === 'AbortError') throw new Error('A ENEM API demorou demais para responder. Tente novamente.');
      if (error instanceof TypeError) throw new Error('Não foi possível acessar a ENEM API. Verifique sua conexão e tente novamente.');
      throw error;
    } finally {
      clearTimeout(timer);
    }
  }

  function listExams() {
    if (!examsPromise) examsPromise = getJson(`${BASE}/exams`).then(data => {
      if (!Array.isArray(data)) throw new Error('A lista de edições da ENEM API veio em um formato inesperado.');
      return data.filter(exam => Number.isInteger(Number(exam.year))).sort((a, b) => b.year - a.year);
    }).catch(error => { examsPromise = null; throw error; });
    return examsPromise;
  }

  function shuffle(items) {
    const result = [...items];
    for (let i = result.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [result[i], result[j]] = [result[j], result[i]];
    }
    return result;
  }

  async function getQuestionPage(year, language) {
    const key = `${year}:${language || ''}`;
    if (!questionPages.has(key)) {
      const elapsed = Date.now() - lastUncachedRequestAt;
      if (lastUncachedRequestAt && elapsed < 1100) await new Promise(resolve => setTimeout(resolve, 1100 - elapsed));
      lastUncachedRequestAt = Date.now();
      const url = new URL(`${BASE}/exams/${year}/questions`);
      url.searchParams.set('limit', '50');
      url.searchParams.set('offset', '0');
      if (language) url.searchParams.set('language', language);
      const pending = getJson(url).then(data => {
        if (!Array.isArray(data.questions)) throw new Error(`A lista de questões do ENEM ${year} veio em um formato inesperado.`);
        return data.questions;
      }).catch(error => { questionPages.delete(key); throw error; });
      questionPages.set(key, pending);
    }
    return questionPages.get(key);
  }

  async function getStudySet({ count, area, subject, content, answers = [], unansweredOnly = false, wrongFirst = false }) {
    const language = subject === 'Inglês' ? 'ingles' : subject === 'Espanhol' ? 'espanhol' : '';
    if (content || (subject && !language)) { const error = new Error(unsupportedFilter); error.kind = 'unsupported-filter'; throw error; }
    const exams = await listExams();
    const discipline = areaCodes[area] || '';
    const recentYears = exams.slice(0, 8);
    const alreadyAnswered = new Set(answers.map(item => item.questionId).filter(Boolean));
    const wrongIds = new Set(answers.filter(item => !item.correct && item.questionId).map(item => item.questionId));
    const selected = [];
    const seen = new Set();
    let firstError;

    for (const exam of recentYears) {
      try {
        const questions = await getQuestionPage(exam.year, language);
        for (const question of questions) {
          if (discipline && question.discipline !== discipline) continue;
          if (language && question.language !== language) continue;
          const id = `${question.year}-${question.index}-${question.language || ''}`;
          if (seen.has(id) || (unansweredOnly && alreadyAnswered.has(id))) continue;
          if (!question.correctAlternative || !Array.isArray(question.alternatives) || question.alternatives.length < 2) continue;
          seen.add(id);
          selected.push({ ...question, id });
        }
      } catch (error) {
        firstError ||= error;
      }
      if (selected.length >= count) break;
    }
    if (!selected.length && firstError) throw firstError;
    const pool = shuffle(selected);
    if (wrongFirst) pool.sort((a, b) => Number(wrongIds.has(b.id)) - Number(wrongIds.has(a.id)));
    return pool.slice(0, count);
  }

  window.EnemApi = { listExams, getStudySet, unsupportedFilter };
})();
