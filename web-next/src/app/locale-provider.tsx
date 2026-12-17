"use client";
import {createContext, useContext, useState, useEffect} from "react";
import enMessages from "@/lib/i18n/en.json";
import viMessages from "@/lib/i18n/vi.json";
import {detectLocale, type Locale} from "@/lib/i18n/locale";

const Context = createContext<{locale: Locale; choose: (value: Locale | "auto") => void}>({
  locale: "vi",
  choose: () => {},
});

const catalogs: Record<Locale, Record<string, string>> = {
  vi: viMessages as Record<string, string>,
  en: enMessages as Record<string, string>,
  // id = chuỗi gốc trong code (tiếng Indonesia)
  id: {},
};

export function translate(text: string, locale: Locale) {
  const clean = text.replace(/\s+/g, " ").trim();
  let value = clean;
  if (locale === "vi") {
    value = catalogs.vi[clean] || clean;
  } else if (locale === "en") {
    value = catalogs.en[clean] || clean;
  }
  // locale === 'id' giữ nguyên chuỗi gốc
  return (text.startsWith(" ") ? " " : "") + value + (text.endsWith(" ") ? " " : "");
}

export function useLocale() {
  const c = useContext(Context);
  return {...c, t: (text: string) => translate(text, c.locale)};
}

export function T({text}: {text: unknown}) {
  const {locale} = useContext(Context);
  return typeof text === "string" ? translate(text, locale) : (text as React.ReactNode);
}

export default function LocaleProvider({
  initialLocale,
  children,
}: {
  initialLocale: Locale;
  children: React.ReactNode;
}) {
  const [locale, setLocale] = useState(initialLocale);
  useEffect(() => {
    document.documentElement.lang = locale;
  }, [locale]);

  function choose(value: Locale | "auto") {
    document.cookie =
      value === "auto"
        ? "rdpfree_locale=; Path=/; Max-Age=0; SameSite=Lax; Secure"
        : `rdpfree_locale=${value}; Path=/; Max-Age=31536000; SameSite=Lax; Secure`;
    setLocale(value === "auto" ? detectLocale(navigator.languages.join(",")) : value);
  }

  return <Context.Provider value={{locale, choose}}>{children}</Context.Provider>;
}

export function LanguageSwitcher() {
  const {locale, choose} = useContext(Context);
  return (
    <div className="language-switcher" role="group" aria-label="Ngôn ngữ / Language">
      <button type="button" aria-pressed={locale === "vi"} onClick={() => choose("vi")}>
        VI
      </button>
      <button type="button" aria-pressed={locale === "id"} onClick={() => choose("id")}>
        ID
      </button>
      <button type="button" aria-pressed={locale === "en"} onClick={() => choose("en")}>
        EN
      </button>
      <button type="button" title="Theo ngôn ngữ trình duyệt" onClick={() => choose("auto")}>
        Auto
      </button>
    </div>
  );
}

export function confirmLocalized(message: string) {
  const lang = document.documentElement.lang;
  const locale: Locale = lang === "en" ? "en" : lang === "id" ? "id" : "vi";
  return window.confirm(translate(message, locale));
}
