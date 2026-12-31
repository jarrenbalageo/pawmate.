import Image from "next/image";
import Link from "next/link";

const modes = [
  {
    title: "Breeding",
    body: "Compare profiles and shared health records.",
    href: "#how",
    cta: "See how",
    image: "/images/mode-breeding.jpg",
    alt: "Healthy golden retriever sitting calmly",
    bg: "#193927",
    gradient: "linear-gradient(90deg, #163323 0%, #193927 56%, rgba(25,57,39,0) 76%)",
  },
  {
    title: "Playdate",
    body: "Nearby pets for supervised play and walks.",
    href: "#how",
    cta: "See how",
    image: "/images/mode-playdate.jpg",
    alt: "Happy Welsh Corgi smiling",
    bg: "#f87654",
    gradient: "linear-gradient(90deg, #c64827 0%, #d85735 46%, rgba(248,118,84,0) 74%)",
  },
  {
    title: "Companion",
    body: "Calm companionship and gradual first meetings.",
    href: "#how",
    cta: "See how",
    image: "/images/mode-companion.jpg",
    alt: "Calm cream and ginger cat sitting politely",
    bg: "#cf985f",
    gradient: "linear-gradient(90deg, #8b5b2c 0%, #a5703c 46%, rgba(207,152,95,0) 74%)",
  },
] as const;

const steps = [
  {
    num: "1",
    badge: "bg-[#f4d6ca] text-[#7a3721]",
    title: "Add your pet",
    body: "Photos, age, temperament, and the matching modes you want to turn on.",
  },
  {
    num: "2",
    badge: "bg-[#f6e1a0] text-[#6d4f10]",
    title: "Review fit and shared records",
    body: "See what fits, what is missing, and any health records the other owner chose to share.",
  },
  {
    num: "3",
    badge: "bg-primary-tint text-primary-dark",
    title: "Match, then talk",
    body: "A conversation opens only after both owners like the match.",
  },
] as const;

const trustItems = [
  {
    title: "Private by default",
    body: "Health documents stay private until an owner chooses to share a summary.",
    icon: "shield",
  },
  {
    title: "Honest verification",
    body: "Verified means a reviewer checked the file against the record, not a health guarantee.",
    icon: "check",
  },
  {
    title: "Approximate location",
    body: "Your exact home address stays private. Other owners see a city or distance.",
    icon: "pin",
  },
] as const;

const faqs = [
  [
    "Does a verified badge guarantee a healthy pet?",
    "No. Verified means a reviewer checked an uploaded document against the record details. Always consult a qualified veterinarian before any breeding decision.",
  ],
  [
    "Who can see my pet’s health documents?",
    "Uploaded documents stay private by default. Only you and authorized reviewers can open the files, and other owners only see summaries you choose to share.",
  ],
  [
    "Is my exact home address shown on my profile?",
    "No. Other owners only see a general area or approximate distance so you stay in control of where and when you meet.",
  ],
  [
    "Can I use Pawmate for both dogs and cats?",
    "Yes. You can build profiles for dogs and cats and switch between Breeding, Playdate, and Companion modes per pet.",
  ],
] as const;

function CardWave() {
  return (
    <svg
      viewBox="0 0 360 18"
      preserveAspectRatio="none"
      aria-hidden="true"
      className="pointer-events-none absolute inset-x-0 -bottom-px z-20 h-4 w-full text-white"
    >
      <path
        fill="currentColor"
        d="M0 10 C 30 0, 60 18, 90 9 C 120 0, 150 18, 180 9 C 210 0, 240 18, 270 9 C 300 0, 330 18, 360 9 L 360 18 L 0 18 Z"
      />
    </svg>
  );
}

function TrustIcon({ kind }: { kind: (typeof trustItems)[number]["icon"] }) {
  if (kind === "shield") {
    return (
      <svg viewBox="0 0 24 24" className="size-6 text-primary" fill="none" stroke="currentColor" strokeWidth="1.9" aria-hidden="true">
        <path strokeLinecap="round" strokeLinejoin="round" d="M12 3 5 6v6c0 4.6 3 7.8 7 9 4-1.2 7-4.4 7-9V6l-7-3Z" />
        <path strokeLinecap="round" strokeLinejoin="round" d="m9.5 12 1.8 1.8L15 10" />
      </svg>
    );
  }
  if (kind === "check") {
    return (
      <svg viewBox="0 0 24 24" className="size-6 text-accent-strong" fill="none" stroke="currentColor" strokeWidth="1.9" aria-hidden="true">
        <rect x="4" y="3" width="16" height="18" rx="3" />
        <path strokeLinecap="round" strokeLinejoin="round" d="M8 8h8M8 12h4M9 16.5l1.5 1.5 3.5-3.5" />
      </svg>
    );
  }
  return (
    <svg viewBox="0 0 24 24" className="size-6 text-primary" fill="none" stroke="currentColor" strokeWidth="1.9" aria-hidden="true">
      <path strokeLinecap="round" strokeLinejoin="round" d="M12 21s6-5.2 6-10.2A6 6 0 1 0 6 10.8C6 15.8 12 21 12 21Z" />
      <circle cx="12" cy="10.5" r="2.2" />
    </svg>
  );
}

function PawSilhouette({ className }: { className?: string }) {
  return (
    <svg viewBox="0 0 64 64" className={className} fill="currentColor" aria-hidden="true">
      <ellipse cx="14" cy="24" rx="5.5" ry="7.5" transform="rotate(-24 14 24)" />
      <ellipse cx="26" cy="14" rx="6" ry="8" transform="rotate(-8 26 14)" />
      <ellipse cx="40" cy="14" rx="6" ry="8" transform="rotate(8 40 14)" />
      <ellipse cx="51" cy="25" rx="5.5" ry="7.5" transform="rotate(24 51 25)" />
      <path d="M32 27c-9.5 0-16 8-14 16.5 1.2 5.2 6.5 7.5 14 6.5 7.5 1 12.8-1.3 14-6.5 2-8.5-4.5-16.5-14-16.5Z" />
    </svg>
  );
}

export default function HomePage() {
  return (
    <main className="bg-white">
      {/* Hero */}
      <section className="relative overflow-hidden bg-hero pt-4 pb-10 md:pt-8 lg:pb-0">
        <div className="mx-auto grid w-full max-w-6xl items-end gap-10 px-5 lg:grid-cols-12">
          {/* Left: Headline + Editorial Pet Collage */}
          <div className="lg:col-span-7">
            <h1 className="max-w-xl text-4xl leading-[1.06] font-extrabold tracking-[-0.035em] text-foreground sm:text-5xl md:text-[3.5rem]">
              Match every pet with real care.
            </h1>

            <div className="relative mt-8 flex min-h-[260px] items-end sm:min-h-[330px]">
              {/* Playful dashed trail */}
              <svg
                viewBox="0 0 180 120"
                fill="none"
                aria-hidden="true"
                className="pointer-events-none absolute -left-8 bottom-8 hidden w-40 text-foreground/45 sm:block"
              >
                <path
                  d="M4 96 C 48 112, 74 52, 56 36 C 42 24, 28 56, 60 72 C 92 88, 128 60, 168 24"
                  stroke="currentColor"
                  strokeWidth="1.5"
                  strokeDasharray="4 4"
                  strokeLinecap="round"
                />
              </svg>

              {/* Main D-Arch Golden Retriever Portrait */}
              <div className="relative ml-8 h-[245px] w-[245px] overflow-hidden rounded-r-full bg-[#f9c351] sm:ml-24 sm:h-[320px] sm:w-[330px]">
                <Image
                  src="/images/hero-golden.jpg"
                  alt="Smiling golden retriever puppy"
                  fill
                  priority
                  sizes="(max-width: 640px) 245px, 330px"
                  className="object-cover object-bottom"
                />
              </div>

              {/* Coral Cat Badge */}
              <div className="absolute top-12 left-0 z-10 size-24 overflow-hidden rounded-full border-4 border-hero bg-[#fa8365] sm:top-16 sm:left-10 sm:size-28">
                <Image
                  src="/images/hero-cat.jpg"
                  alt="Friendly tabby cat portrait"
                  fill
                  priority
                  sizes="112px"
                  className="object-cover object-top"
                />
              </div>

              {/* Forest Green Circle Poodle Badge */}
              <div className="absolute -top-2 right-0 z-10 size-24 overflow-hidden rounded-full border-4 border-hero bg-[#294735] sm:right-6 sm:size-32">
                <Image
                  src="/images/hero-poodle.jpg"
                  alt="Apricot toy poodle portrait"
                  fill
                  priority
                  sizes="128px"
                  className="object-cover object-top"
                />
              </div>
            </div>
          </div>

          {/* Right: Two-part Callout Card + Intro + Mode Link */}
          <div className="flex flex-col justify-between gap-8 lg:col-span-5 lg:pb-12">
            <div className="w-full max-w-xs overflow-hidden rounded-2xl lg:ml-auto">
              <Link
                href="/welfare"
                className="flex items-start justify-between gap-3 bg-hero-card px-5 py-4 text-sm font-bold text-foreground transition-colors hover:bg-[#f2d3c2]"
              >
                <span>Welfare comes before every match</span>
                <span aria-hidden="true" className="text-base leading-none">↗</span>
              </Link>
              <div className="mt-0.5 bg-[#f9e7dc] px-5 py-4 text-xs leading-5 text-muted">
                Safety checks run before profiles appear. A match is an introduction, never breeding clearance.
              </div>
            </div>

            <div className="space-y-6 lg:pl-4">
              <p className="max-w-sm text-base leading-7 text-foreground/85">
                Find breeding partners, nearby playmates, and calm companions with{" "}
                <span className="font-semibold underline decoration-primary decoration-2 underline-offset-4">
                  health records
                </span>{" "}
                and verification kept clearly in view.
              </p>

              <a
                href="#modes"
                className="group inline-flex items-center gap-4 text-lg font-bold tracking-tight text-foreground"
              >
                <span className="flex -space-x-2">
                  <span className="relative size-10 overflow-hidden rounded-full border-2 border-hero bg-[#294735]">
                    <Image src="/images/hero-poodle.jpg" alt="" fill sizes="40px" className="object-cover object-top" />
                  </span>
                  <span className="relative size-10 overflow-hidden rounded-full border-2 border-hero bg-[#fa8365]">
                    <Image src="/images/hero-cat.jpg" alt="" fill sizes="40px" className="object-cover object-top" />
                  </span>
                </span>
                <span>3 Matching Modes</span>
                <span aria-hidden="true" className="transition-transform group-hover:translate-x-1">→</span>
              </a>
            </div>
          </div>
        </div>
      </section>

      {/* Three Color-Blocked Mode Cards */}
      <section id="modes" className="mx-auto w-full max-w-6xl px-5 py-14 md:py-16">
        <div className="grid gap-5 md:grid-cols-3">
          {modes.map((mode) => (
            <article
              key={mode.title}
              style={{ backgroundColor: mode.bg }}
              className="relative flex min-h-[196px] overflow-hidden rounded-2xl text-white shadow-xs"
            >
              {/* Seamless photo on the right */}
              <div className="absolute inset-y-0 right-0 w-[60%]">
                <Image
                  src={mode.image}
                  alt={mode.alt}
                  fill
                  sizes="(max-width: 768px) 60vw, 240px"
                  className="object-cover object-top"
                />
              </div>
              {/* Smooth gradient ensuring AA text contrast with zero seam */}
              <div className="absolute inset-0 z-10" style={{ background: mode.gradient }} />

              <div className="relative z-20 flex max-w-[62%] flex-col justify-between p-6 pb-8">
                <div>
                  <h2 className="text-xl font-bold tracking-tight">{mode.title}</h2>
                  <p className="mt-1.5 text-xs leading-5 text-white/95">{mode.body}</p>
                </div>
                <a
                  href={mode.href}
                  className="mt-5 inline-flex h-8 w-fit items-center rounded-full bg-white px-4 text-xs font-bold text-foreground transition-opacity hover:opacity-90"
                >
                  {mode.cta}
                </a>
              </div>
              <CardWave />
            </article>
          ))}
        </div>
      </section>

      {/* Split Numbered "How it works" Section */}
      <section id="how" className="bg-hero py-16 md:py-20">
        <div className="mx-auto grid w-full max-w-6xl items-center gap-12 px-5 md:grid-cols-12">
          <div className="flex justify-center md:col-span-5">
            <div className="relative size-64 overflow-hidden rounded-full bg-[#005345] shadow-md sm:size-80">
              <Image
                src="/images/how-beagle.jpg"
                alt="Happy smiling beagle dog"
                fill
                sizes="(max-width: 640px) 256px, 320px"
                className="object-cover object-top"
              />
            </div>
          </div>

          <div className="md:col-span-7">
            <h2 className="text-3xl font-extrabold tracking-tight text-foreground sm:text-4xl">
              How matching works
            </h2>
            <ol className="mt-8 space-y-6">
              {steps.map((step) => (
                <li key={step.num} className="flex items-start gap-4">
                  <span
                    className={`mt-0.5 flex size-9 shrink-0 items-center justify-center rounded-full text-sm font-bold ${step.badge}`}
                  >
                    {step.num}
                  </span>
                  <div>
                    <h3 className="text-base font-bold text-foreground">{step.title}</h3>
                    <p className="mt-1 text-sm leading-6 text-muted">{step.body}</p>
                  </div>
                </li>
              ))}
            </ol>

            <Link
              href="/welfare"
              className="mt-8 inline-flex h-11 items-center rounded-full bg-accent-strong px-7 text-sm font-semibold text-white transition-colors hover:bg-[#c95530]"
            >
              Read welfare policy
            </Link>
          </div>
        </div>
      </section>

      {/* Trust Pillars */}
      <section id="trust" className="mx-auto w-full max-w-6xl px-5 pt-16 pb-12 md:pt-20">
        <div className="mx-auto max-w-xl text-center">
          <h2 className="text-3xl font-extrabold tracking-tight text-foreground sm:text-4xl">
            Care for them, match them well.
          </h2>
        </div>

        <div className="mt-10 grid gap-8 md:grid-cols-3">
          {trustItems.map((item) => (
            <div key={item.title} className="flex flex-col items-center text-center">
              <div className="flex size-12 items-center justify-center rounded-2xl bg-primary-soft">
                <TrustIcon kind={item.icon} />
              </div>
              <h3 className="mt-4 text-base font-bold text-foreground">{item.title}</h3>
              <p className="mt-1.5 max-w-xs text-sm leading-6 text-muted">{item.body}</p>
            </div>
          ))}
        </div>
      </section>

      {/* Full-Width Warm Honey Pet Group Banner */}
      <section className="relative overflow-hidden bg-[#f7ba26]">
        <PawSilhouette className="pointer-events-none absolute top-6 left-8 size-14 -rotate-12 text-[#de9e0e]/45" />
        <PawSilhouette className="pointer-events-none absolute top-10 right-10 size-16 rotate-12 text-[#de9e0e]/45" />
        <PawSilhouette className="pointer-events-none absolute bottom-10 left-1/5 size-10 rotate-6 text-[#de9e0e]/35" />

        <div className="relative mx-auto max-w-5xl px-4 pt-6">
          <div
            className="relative mx-auto aspect-[16/9] max-h-[360px] w-full overflow-hidden"
            style={{
              maskImage: "linear-gradient(90deg, transparent 0%, black 14%, black 86%, transparent 100%)",
              WebkitMaskImage: "linear-gradient(90deg, transparent 0%, black 14%, black 86%, transparent 100%)",
            }}
          >
            <Image
              src="/images/banner-pets.jpg"
              alt="Golden retriever, Australian Shepherd, French bulldog, and tabby cat sitting together"
              fill
              sizes="(max-width: 1024px) 100vw, 1024px"
              className="object-contain object-bottom"
            />
            <div
              className="pointer-events-none absolute inset-x-0 top-0 h-14"
              style={{ background: "linear-gradient(180deg, #f7ba26 0%, rgba(247,186,38,0) 100%)" }}
            />
          </div>
        </div>

        <svg
          viewBox="0 0 1440 28"
          preserveAspectRatio="none"
          aria-hidden="true"
          className="relative z-10 -mt-1 block h-6 w-full text-white"
        >
          <path
            fill="currentColor"
            d="M0 16 C 120 0, 240 28, 360 14 C 480 0, 600 28, 720 14 C 840 0, 960 28, 1080 14 C 1200 0, 1320 28, 1440 14 L 1440 28 L 0 28 Z"
          />
        </svg>
      </section>

      {/* Frequently Asked Questions */}
      <section id="faq" className="mx-auto w-full max-w-3xl px-5 py-16 md:py-20">
        <div className="text-center">
          <h2 className="inline-block text-3xl font-extrabold tracking-tight text-foreground sm:text-4xl">
            Frequently Asked Questions
          </h2>
          <svg viewBox="0 0 220 12" fill="none" aria-hidden="true" className="mx-auto mt-1 h-3 w-48 text-honey">
            <path d="M4 9 C 62 2, 152 2, 216 8" stroke="currentColor" strokeWidth="3" strokeLinecap="round" />
          </svg>
        </div>

        <div className="mt-10 divide-y divide-border border-t border-b border-border">
          {faqs.map(([question, answer], idx) => (
            <details key={question} open={idx === 0} className="group py-5">
              <summary className="flex cursor-pointer list-none items-center justify-between gap-4 text-left text-base font-bold text-foreground">
                <span>{question}</span>
                <span
                  aria-hidden="true"
                  className="flex size-7 shrink-0 items-center justify-center rounded-full text-lg font-medium text-muted transition-transform duration-200 group-open:rotate-45"
                >
                  +
                </span>
              </summary>
              <p className="mt-3 pr-10 text-sm leading-6 text-muted">{answer}</p>
            </details>
          ))}
        </div>
      </section>
    </main>
  );
}
