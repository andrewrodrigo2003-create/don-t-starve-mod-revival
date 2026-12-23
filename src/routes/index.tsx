import { createFileRoute } from "@tanstack/react-router";
import {
  Anvil,
  ArrowDown,
  ArrowUpRight,
  CalendarDays,
  Hammer,
  Languages,
  ScanSearch,
  Swords,
  TreePine,
  Users,
  Wrench,
  type LucideIcon,
} from "lucide-react";
import { useEffect, useRef, type ReactNode } from "react";

export const Route = createFileRoute("/")({
  head: () => ({
    meta: [
      { title: "Mods do Andrew — Painel de desenvolvimento" },
      {
        name: "description",
        content:
          "Estado atual, próximos passos e prazos dos mods de Don't Starve Together de Andrew.",
      },
      { property: "og:title", content: "Mods do Andrew — Painel de desenvolvimento" },
      {
        property: "og:description",
        content: "Um painel simples para acompanhar os mods de Don't Starve Together de Andrew.",
      },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
    ],
  }),
  component: Index,
});

type Project = {
  title: string;
  state: string;
  nextStep: string;
  icon: LucideIcon;
};

const workshopProjects: Project[] = [
  {
    title: "MAM — Metals and More Reforged",
    state: "Em migração",
    nextStep: "Concluir a migração das armas quebradas para o mod de combate.",
    icon: Anvil,
  },
  {
    title: "Woodie — Árvore lunar x sombria",
    state: "Rascunho",
    nextStep: "Transformar o rascunho em protótipo.",
    icon: TreePine,
  },
];

const drawingProjects: Project[] = [
  {
    title: "Combate",
    state: "Em desenho",
    nextStep: "Estruturar o mod que receberá as armas migradas do MAM.",
    icon: Swords,
  },
  {
    title: "NPCs",
    state: "Em desenho",
    nextStep: "Concluir o desenho do mod.",
    icon: Users,
  },
  {
    title: "Beyond the Forge",
    state: "Em desenho",
    nextStep: "Concluir o desenho do mod.",
    icon: Hammer,
  },
];

function Reveal({
  children,
  className = "",
  delay = 0,
}: {
  children: ReactNode;
  className?: string;
  delay?: number;
}) {
  const ref = useRef<HTMLDivElement>(null);

  useEffect(() => {
    document.documentElement.dataset["appReady"] = "true";
    const node = ref.current;
    if (!node) return;

    if (!("IntersectionObserver" in window)) {
      node.dataset["visible"] = "true";
      return;
    }

    const observer = new IntersectionObserver(
      ([entry]) => {
        if (entry?.isIntersecting) {
          node.dataset["visible"] = "true";
          observer.disconnect();
        }
      },
      { threshold: 0.12 },
    );

    observer.observe(node);
    return () => observer.disconnect();
  }, []);

  return (
    <div ref={ref} data-reveal="" className={className} style={{ transitionDelay: `${delay}ms` }}>
      {children}
    </div>
  );
}

function Deadline() {
  return (
    <div>
      <p className="data-label">Prazo</p>
      <p className="mt-2 flex items-center gap-2 text-sm font-semibold text-foreground">
        <CalendarDays className="size-4 text-muted-foreground" aria-hidden="true" />
        Sem prazo definido
      </p>
    </div>
  );
}

function ProjectCard({ project }: { project: Project }) {
  const Icon = project.icon;

  return (
    <article className="project-card flex h-full flex-col rounded-2xl border bg-card p-6 sm:p-7">
      <div className="flex items-start justify-between gap-4">
        <div className="icon-tile">
          <Icon className="size-5" strokeWidth={1.7} aria-hidden="true" />
        </div>
        <span className="status-badge">{project.state}</span>
      </div>
      <h3 className="mt-6 max-w-md font-display text-3xl leading-tight text-balance">
        {project.title}
      </h3>
      <div className="mt-auto grid gap-6 border-t pt-6 sm:grid-cols-[minmax(0,1fr)_auto] sm:items-end">
        <div>
          <p className="data-label">Próximo passo</p>
          <p className="mt-2 max-w-md text-sm leading-relaxed font-medium text-foreground">
            {project.nextStep}
          </p>
        </div>
        <Deadline />
      </div>
    </article>
  );
}

function Index() {
  return (
    <div className="min-h-screen overflow-x-hidden bg-background text-foreground">
      <header className="sticky top-0 z-50 border-b bg-background/90 backdrop-blur-md">
        <div className="page-shell flex h-[73px] items-center justify-between gap-6">
          <a
            href="#inicio"
            className="group flex items-center gap-3 rounded-sm focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-ring"
            aria-label="Voltar ao início"
          >
            <span className="grid size-8 place-items-center rounded-full border border-foreground/20 font-mono text-xs font-medium transition-colors group-hover:bg-foreground group-hover:text-background">
              A
            </span>
            <span className="text-xs font-bold tracking-[0.16em] uppercase">
              Andrew <span className="mx-1 text-muted-foreground">/</span> Mods
            </span>
          </a>

          <nav className="flex items-center gap-5 sm:gap-8" aria-label="Navegação principal">
            <a className="nav-link hidden sm:block" href="#projetos">
              Projetos
            </a>
            <a className="nav-link hidden md:block" href="#prioridade">
              Prioridade
            </a>
            <span className="flex items-center gap-2 border-l pl-5 font-mono text-[11px] tracking-wide text-muted-foreground sm:pl-8">
              <span className="size-1.5 rounded-full bg-primary" aria-hidden="true" />
              23/12/2026
            </span>
          </nav>
        </div>
      </header>

      <main>
        <section
          id="inicio"
          className="hero-grid relative flex min-h-[calc(100svh-73px)] scroll-mt-20 flex-col overflow-hidden border-b"
        >
          <div className="hero-watermark" aria-hidden="true">
            DST
          </div>
          <div className="page-shell relative z-10 grid flex-1 items-center gap-14 py-16 lg:grid-cols-12 lg:gap-12 lg:py-20">
            <div className="lg:col-span-7">
              <div className="hero-reveal hero-delay-1 flex items-center gap-3">
                <span className="h-px w-10 bg-accent" aria-hidden="true" />
                <p className="eyebrow text-accent">Caderno de desenvolvimento</p>
              </div>

              <h1 className="hero-reveal hero-delay-2 mt-7 font-display text-[clamp(4.6rem,10vw,9.5rem)] leading-[0.78] tracking-[-0.055em] text-balance">
                Ideias em
                <span className="mt-3 block pl-[0.35em] italic text-primary">forja.</span>
              </h1>

              <p className="hero-reveal hero-delay-3 mt-10 max-w-lg text-base leading-relaxed text-muted-foreground sm:text-lg">
                O estado atual dos mods de Don&apos;t Starve Together de Andrew. Sem ruído: apenas o
                que está acontecendo e qual é o próximo passo.
              </p>

              <div className="hero-reveal hero-delay-4 mt-10 flex flex-wrap items-center gap-4">
                <a href="#projetos" className="button-primary group">
                  Ver os projetos
                  <ArrowDown
                    className="size-4 transition-transform duration-300 group-hover:translate-y-1"
                    aria-hidden="true"
                  />
                </a>
                <a href="#prioridade" className="button-quiet group">
                  Prioridade atual
                  <ArrowUpRight
                    className="size-4 transition-transform duration-300 group-hover:translate-x-0.5 group-hover:-translate-y-0.5"
                    aria-hidden="true"
                  />
                </a>
              </div>
            </div>

            <div className="hero-reveal hero-delay-3 lg:col-span-5">
              <article
                id="prioridade"
                className="priority-card relative scroll-mt-28 overflow-hidden rounded-3xl bg-primary p-7 text-primary-foreground shadow-2xl shadow-primary/15 sm:p-9"
              >
                <div className="priority-orbit" aria-hidden="true">
                  <span />
                </div>
                <div className="relative z-10">
                  <div className="flex items-center justify-between gap-4">
                    <p className="eyebrow text-primary-foreground/65">Maior prioridade</p>
                    <div className="grid size-11 place-items-center rounded-full border border-primary-foreground/20">
                      <ScanSearch className="size-5" strokeWidth={1.6} aria-hidden="true" />
                    </div>
                  </div>

                  <div className="mt-14">
                    <div className="flex flex-wrap items-center gap-3">
                      <h2 className="font-display text-5xl tracking-tight sm:text-6xl">
                        ModXpector
                      </h2>
                      <span className="rounded-full border border-primary-foreground/20 px-3 py-1 font-mono text-xs text-primary-foreground/75">
                        6.8.0-dev
                      </span>
                    </div>
                    <div className="mt-5 flex flex-wrap gap-2">
                      <span className="rounded-full bg-accent px-3 py-1.5 text-xs font-bold text-accent-foreground">
                        Pronto para Steam
                      </span>
                      <span className="rounded-full border border-primary-foreground/20 px-3 py-1.5 text-xs font-semibold text-primary-foreground/75">
                        Não publicado
                      </span>
                    </div>
                  </div>

                  <div className="mt-10 border-y border-primary-foreground/15 py-6">
                    <p className="data-label text-primary-foreground/50">Diagnóstico</p>
                    <div className="mt-2 flex items-baseline gap-3">
                      <strong className="font-display text-5xl font-normal">79</strong>
                      <span className="text-sm text-primary-foreground/70">regras</span>
                    </div>
                  </div>

                  <div className="mt-7 grid gap-7 sm:grid-cols-[minmax(0,1fr)_auto] sm:items-end lg:grid-cols-1 xl:grid-cols-[minmax(0,1fr)_auto]">
                    <div>
                      <p className="data-label text-primary-foreground/50">Próximo passo</p>
                      <p className="mt-2 text-sm leading-relaxed font-semibold">
                        Preparar a publicação na Steam.
                      </p>
                    </div>
                    <div>
                      <p className="data-label text-primary-foreground/50">Prazo</p>
                      <p className="mt-2 font-mono text-sm font-medium">Até 14/01/2027</p>
                    </div>
                  </div>
                </div>
              </article>
            </div>
          </div>

          <div className="page-shell relative z-10 flex items-center justify-between border-t border-foreground/10 py-5">
            <p className="font-mono text-[11px] tracking-wide text-muted-foreground uppercase">
              Estado registrado em 23 de dezembro de 2026
            </p>
            <a
              href="#projetos"
              className="hidden items-center gap-2 text-xs font-semibold text-muted-foreground transition-colors hover:text-foreground sm:flex"
            >
              Continuar
              <ArrowDown className="size-3.5" aria-hidden="true" />
            </a>
          </div>
        </section>

        <section id="projetos" className="scroll-mt-20 py-20 sm:py-28">
          <div className="page-shell">
            <Reveal>
              <div className="grid gap-6 border-b pb-10 md:grid-cols-2 md:items-end">
                <div>
                  <p className="eyebrow text-accent">No banco de trabalho</p>
                  <h2 className="mt-4 max-w-xl font-display text-5xl leading-[0.95] tracking-tight text-balance sm:text-6xl">
                    Cada mod, um próximo passo.
                  </h2>
                </div>
                <p className="max-w-md text-sm leading-relaxed text-muted-foreground md:justify-self-end">
                  Uma leitura rápida do que está em andamento, do que ainda é rascunho e do que
                  continua no desenho.
                </p>
              </div>
            </Reveal>

            <Reveal className="mt-8" delay={60}>
              <article className="project-card overflow-hidden rounded-2xl border bg-card">
                <div className="grid lg:grid-cols-[minmax(0,1.15fr)_minmax(0,0.85fr)]">
                  <div className="p-6 sm:p-8 lg:p-10">
                    <div className="flex items-start justify-between gap-4">
                      <div className="icon-tile">
                        <Languages className="size-5" strokeWidth={1.7} aria-hidden="true" />
                      </div>
                      <span className="status-badge">Não publicado</span>
                    </div>
                    <p className="mt-8 font-mono text-xs text-muted-foreground">Candidato 0.10.0</p>
                    <h3 className="mt-2 font-display text-4xl tracking-tight sm:text-5xl">
                      Tradutor de mods
                    </h3>
                    <div className="mt-10">
                      <div className="flex flex-wrap items-end justify-between gap-3">
                        <strong className="font-display text-6xl leading-none font-normal tracking-tight text-primary">
                          26,20%
                        </strong>
                        <p className="max-w-44 text-right text-xs leading-relaxed text-muted-foreground">
                          do interceptável em 137 mods
                        </p>
                      </div>
                      <div
                        className="mt-5 h-2 overflow-hidden rounded-full bg-muted"
                        role="progressbar"
                        aria-label="Cobertura do conteúdo interceptável"
                        aria-valuemin={0}
                        aria-valuemax={100}
                        aria-valuenow={26.2}
                        aria-valuetext="26,20%"
                      >
                        <div className="progress-fill h-full rounded-full bg-accent" />
                      </div>
                    </div>
                  </div>
                  <div className="flex flex-col justify-between gap-10 border-t bg-muted/45 p-6 sm:p-8 lg:border-t-0 lg:border-l lg:p-10">
                    <div>
                      <p className="data-label">Próximo passo</p>
                      <p className="mt-3 max-w-sm text-base leading-relaxed font-medium">
                        Revisar o candidato e ampliar a tradução do conteúdo interceptável.
                      </p>
                    </div>
                    <Deadline />
                  </div>
                </div>
              </article>
            </Reveal>

            <div className="mt-8 grid gap-8 lg:grid-cols-2">
              {workshopProjects.map((project, index) => (
                <Reveal key={project.title} delay={index * 80}>
                  <ProjectCard project={project} />
                </Reveal>
              ))}
            </div>

            <Reveal className="mt-20" delay={40}>
              <div className="flex items-center gap-4">
                <Wrench className="size-4 text-accent" aria-hidden="true" />
                <h3 className="eyebrow">Ainda no desenho</h3>
                <span className="h-px flex-1 bg-border" aria-hidden="true" />
              </div>
            </Reveal>

            <div className="mt-7 grid gap-8 md:grid-cols-3">
              {drawingProjects.map((project, index) => (
                <Reveal key={project.title} delay={index * 80}>
                  <ProjectCard project={project} />
                </Reveal>
              ))}
            </div>
          </div>
        </section>
      </main>

      <footer className="border-t bg-primary text-primary-foreground">
        <div className="page-shell flex flex-col gap-8 py-10 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <p className="eyebrow text-primary-foreground/50">
              Andrew / Don&apos;t Starve Together
            </p>
            <p className="mt-3 font-display text-3xl">Feito para acompanhar, não para complicar.</p>
          </div>
          <a
            href="#inicio"
            className="group inline-flex w-fit items-center gap-2 rounded-sm text-sm font-semibold text-primary-foreground/70 transition-colors hover:text-primary-foreground focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-primary-foreground"
          >
            Voltar ao topo
            <ArrowUpRight
              className="size-4 transition-transform group-hover:-translate-y-0.5 group-hover:translate-x-0.5"
              aria-hidden="true"
            />
          </a>
        </div>
      </footer>
    </div>
  );
}
