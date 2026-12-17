export type Locale = 'vi' | 'id' | 'en';

export function detectLocale(header: string | null | undefined): Locale {
  const prefs = (header || '')
    .split(',')
    .map((raw, index) => {
      const [tag, ...params] = raw.trim().toLowerCase().split(';');
      const q = params.find((p) => p.trim().startsWith('q='));
      return {
        lang: tag.split('-')[0],
        q: q ? Number(q.trim().slice(2)) : 1,
        index,
      };
    })
    .filter((x) => Number.isFinite(x.q) && x.q > 0)
    .sort((a, b) => b.q - a.q || a.index - b.index);

  const hit = prefs.find((x) => x.lang === 'vi' || x.lang === 'id' || x.lang === 'en');
  if (hit?.lang === 'vi' || hit?.lang === 'id' || hit?.lang === 'en') {
    return hit.lang as Locale;
  }
  return 'vi';
}

/** Cookie ưu tiên, sau đó Accept-Language, mặc định tiếng Việt. */
export function preferredLocale(
  cookie: string | null | undefined,
  acceptLanguage: string | null | undefined,
): Locale {
  if (cookie === 'vi' || cookie === 'id' || cookie === 'en') return cookie;
  return detectLocale(acceptLanguage);
}
