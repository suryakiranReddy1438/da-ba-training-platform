# AnalystPath — Data & Business Analyst Training Platform

A React 18 + TypeScript + Vite learning platform foundation for beginner Data Analyst and Business Analyst learners.

## Included in this build
- Responsive learner overview and progress dashboard
- Three Module 1 lessons with learning content and saved reflection notes
- Retail invoice case lab with a 15-row downloadable CSV
- Five-question scenario-based foundations assessment
- Demo PDF certificate download after lesson and quiz completion
- Browser localStorage persistence for demo mode
- Supabase starter schema with learner-scoped Row Level Security policies

## Run locally
```bash
npm install
cp .env.example .env.local
npm run dev
```

## Build
```bash
npm run build
```

Leave Supabase variables blank to use local browser storage. The SQL migration is in `supabase/migrations/001_initial_schema.sql`.

## Production hardening still required
Configure Supabase Auth and connect the client; add trusted server-side instructor/admin authorization; issue and verify certificates server-side; add storage policies, audit logs, privacy controls and RLS tests. The downloadable certificate in this starter is explicitly a demo and is not publicly verifiable. Never expose a Supabase service-role key in browser code.
