-- 0001 · app schema baseline
--
-- The whole 2nd-Brain schema as it stood after supabase/migrations/0001–0038,
-- recreated in its own `app` schema on the Railway Postgres. Generated from a
-- replica built by applying those migrations in order, then hand-edited:
--
--   * every object lives in `app`, not `public`; extension types (halfvec,
--     its operator classes) stay where the extension installed them, in `public`
--   * no Row-Level Security and no policies: there is no PostgREST in front of
--     this database, and the app enforces ownership in code (user_id from the
--     session, never from the request)
--   * no auth.users trigger: there is no `auth` schema here. A profile row is
--     created on first sign-in instead (src/lib/profile/ensure.ts)
--
-- Kept as-is: the content_tsv search column, the FSRS columns, and the sync
-- updated_at / tombstone triggers (the desktop sync engine is removed in
-- Phase 1, together with those triggers).

create extension if not exists vector with schema public;
create extension if not exists pg_trgm with schema public;
create schema if not exists app;

SET check_function_bodies = false;
--
-- Name: directory_item_kind; Type: TYPE; Schema: app
--

CREATE TYPE app.directory_item_kind AS ENUM (
    'saved_article',
    'uploaded_document',
    'user_note'
);

--
-- Name: directory_reading_status; Type: TYPE; Schema: app
--

CREATE TYPE app.directory_reading_status AS ENUM (
    'inbox',
    'reading',
    'done',
    'review'
);

--
-- Name: doc_kind; Type: TYPE; Schema: app
--

CREATE TYPE app.doc_kind AS ENUM (
    'pdf',
    'markdown',
    'text',
    'epub',
    'docx',
    'pptx'
);

--
-- Name: item_kind; Type: TYPE; Schema: app
--

CREATE TYPE app.item_kind AS ENUM (
    'article',
    'document',
    'directory_item'
);

--
-- Name: read_status; Type: TYPE; Schema: app
--

CREATE TYPE app.read_status AS ENUM (
    'unread',
    'read',
    'archived'
);

--
-- Name: sync_record_tombstone(); Type: FUNCTION; Schema: app
--

CREATE FUNCTION app.sync_record_tombstone() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
declare uid uuid;
begin
  if coalesce(current_setting('app.sync_apply', true), '') = '1' then
    return old;
  end if;
  uid := coalesce((to_jsonb(old)->>'user_id')::uuid, (to_jsonb(old)->>'id')::uuid);
  insert into app.sync_tombstones (table_name, row_id, user_id)
  values (TG_TABLE_NAME, old.id, uid);
  return old;
end $$;

--
-- Name: sync_touch_updated_at(); Type: FUNCTION; Schema: app
--

CREATE FUNCTION app.sync_touch_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
  if coalesce(current_setting('app.sync_apply', true), '') = '1' then
    return new;
  end if;
  if (to_jsonb(new) - 'embedding' - 'updated_at' - 'trend_score' - 'cluster_id' - 'trend_scored_at')
     is distinct from
     (to_jsonb(old) - 'embedding' - 'updated_at' - 'trend_score' - 'cluster_id' - 'trend_scored_at') then
    new.updated_at = now();
  end if;
  return new;
end $$;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: ai_jobs; Type: TABLE; Schema: app
--

CREATE TABLE app.ai_jobs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    kind text NOT NULL,
    payload jsonb NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    result_item_id uuid,
    error text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: article_embeddings; Type: TABLE; Schema: app
--

CREATE TABLE app.article_embeddings (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    article_id uuid NOT NULL,
    user_id uuid NOT NULL,
    chunk_index integer DEFAULT 0 NOT NULL,
    embedding public.halfvec(1024),
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: articles; Type: TABLE; Schema: app
--

CREATE TABLE app.articles (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    feed_id uuid NOT NULL,
    folder_id uuid,
    guid text NOT NULL,
    url text NOT NULL,
    title text NOT NULL,
    author text,
    excerpt text,
    full_text text,
    full_text_fetched_at timestamp with time zone,
    publish_date timestamp with time zone,
    read_status app.read_status DEFAULT 'unread'::app.read_status NOT NULL,
    starred boolean DEFAULT false NOT NULL,
    read_later boolean DEFAULT false NOT NULL,
    image_url text,
    word_count integer,
    trend_score real DEFAULT 0 NOT NULL,
    cluster_id uuid,
    trend_scored_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: ask_memory; Type: TABLE; Schema: app
--

CREATE TABLE app.ask_memory (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    fact text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: ask_messages; Type: TABLE; Schema: app
--

CREATE TABLE app.ask_messages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    thread_id uuid NOT NULL,
    user_id uuid NOT NULL,
    role text NOT NULL,
    content text DEFAULT ''::text NOT NULL,
    sources jsonb DEFAULT '[]'::jsonb NOT NULL,
    web_sources jsonb DEFAULT '[]'::jsonb NOT NULL,
    usage jsonb,
    model text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: ask_threads; Type: TABLE; Schema: app
--

CREATE TABLE app.ask_threads (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    title text DEFAULT 'New conversation'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: book_chapters; Type: TABLE; Schema: app
--

CREATE TABLE app.book_chapters (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    document_id uuid NOT NULL,
    user_id uuid NOT NULL,
    idx integer NOT NULL,
    href text NOT NULL,
    title text,
    char_count integer DEFAULT 0 NOT NULL,
    nav_level integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: book_highlights; Type: TABLE; Schema: app
--

CREATE TABLE app.book_highlights (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    document_id uuid NOT NULL,
    chapter_idx integer NOT NULL,
    start_offset integer NOT NULL,
    end_offset integer NOT NULL,
    text text NOT NULL,
    note text,
    color text DEFAULT 'yellow'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: book_nav; Type: TABLE; Schema: app
--

CREATE TABLE app.book_nav (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    document_id uuid NOT NULL,
    user_id uuid NOT NULL,
    idx integer NOT NULL,
    title text NOT NULL,
    level integer DEFAULT 1 NOT NULL,
    chapter_idx integer NOT NULL,
    fragment text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: book_reading_state; Type: TABLE; Schema: app
--

CREATE TABLE app.book_reading_state (
    user_id uuid NOT NULL,
    document_id uuid NOT NULL,
    chapter_idx integer DEFAULT 0 NOT NULL,
    char_offset integer DEFAULT 0 NOT NULL,
    furthest_chapter_idx integer DEFAULT 0 NOT NULL,
    progress_pct real DEFAULT 0 NOT NULL,
    spoiler_safe boolean DEFAULT false NOT NULL,
    font_scale real DEFAULT 1 NOT NULL,
    theme text,
    finished_at timestamp with time zone,
    highlights_note_id uuid,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: brief_feedback; Type: TABLE; Schema: app
--

CREATE TABLE app.brief_feedback (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    section_key text NOT NULL,
    topic_id text,
    verdict text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: daily_briefs; Type: TABLE; Schema: app
--

CREATE TABLE app.daily_briefs (
    user_id uuid NOT NULL,
    fingerprint text NOT NULL,
    prompt_hash text NOT NULL,
    content text NOT NULL,
    source_map jsonb DEFAULT '[]'::jsonb NOT NULL,
    usage jsonb,
    story_memory jsonb DEFAULT '[]'::jsonb NOT NULL,
    generated_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: directory_flashcards; Type: TABLE; Schema: app
--

CREATE TABLE app.directory_flashcards (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    item_id uuid,
    question text NOT NULL,
    answer text NOT NULL,
    ease real DEFAULT 2.5 NOT NULL,
    interval_days integer DEFAULT 0 NOT NULL,
    repetitions integer DEFAULT 0 NOT NULL,
    stability real,
    difficulty real,
    lapses integer DEFAULT 0 NOT NULL,
    last_reviewed_at timestamp with time zone,
    due_date timestamp with time zone DEFAULT now() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: directory_folders; Type: TABLE; Schema: app
--

CREATE TABLE app.directory_folders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    name text NOT NULL,
    parent_id uuid,
    "position" integer DEFAULT 0 NOT NULL,
    is_inbox boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: directory_items; Type: TABLE; Schema: app
--

CREATE TABLE app.directory_items (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    folder_id uuid,
    kind app.directory_item_kind NOT NULL,
    title text NOT NULL,
    content text,
    source_url text,
    article_id uuid,
    document_id uuid,
    metadata jsonb,
    reading_status app.directory_reading_status DEFAULT 'inbox'::app.directory_reading_status NOT NULL,
    embedding public.halfvec(1024),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    content_tsv tsvector GENERATED ALWAYS AS (to_tsvector('english'::regconfig, ((COALESCE(title, ''::text) || ' '::text) || COALESCE(content, ''::text)))) STORED,
    preview text GENERATED ALWAYS AS ("substring"(content, 1, 240)) STORED
);

--
-- Name: directory_links; Type: TABLE; Schema: app
--

CREATE TABLE app.directory_links (
    source_item_id uuid NOT NULL,
    target_item_id uuid NOT NULL,
    user_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: directory_tasks; Type: TABLE; Schema: app
--

CREATE TABLE app.directory_tasks (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    item_id uuid NOT NULL,
    text text NOT NULL,
    done boolean DEFAULT false NOT NULL,
    due_date timestamp with time zone,
    line_index integer NOT NULL,
    raw_line text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: document_chunks; Type: TABLE; Schema: app
--

CREATE TABLE app.document_chunks (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    document_id uuid NOT NULL,
    user_id uuid NOT NULL,
    chunk_index integer NOT NULL,
    content text NOT NULL,
    token_count integer,
    chapter_index integer,
    embedding public.halfvec(1024),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: documents; Type: TABLE; Schema: app
--

CREATE TABLE app.documents (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    folder_id uuid,
    title text NOT NULL,
    kind app.doc_kind NOT NULL,
    source_url text,
    storage_path text,
    size_bytes bigint,
    page_count integer,
    full_text text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: external_stories; Type: TABLE; Schema: app
--

CREATE TABLE app.external_stories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    url text NOT NULL,
    title text NOT NULL,
    outlet text,
    source text NOT NULL,
    topic_id text,
    volume real DEFAULT 0 NOT NULL,
    source_count integer DEFAULT 1 NOT NULL,
    published_at timestamp with time zone,
    fetched_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: feeds; Type: TABLE; Schema: app
--

CREATE TABLE app.feeds (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    folder_id uuid,
    url text NOT NULL,
    title text NOT NULL,
    description text,
    site_url text,
    icon_url text,
    last_fetched_at timestamp with time zone,
    last_error text,
    etag text,
    last_modified text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: folders; Type: TABLE; Schema: app
--

CREATE TABLE app.folders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    name text NOT NULL,
    parent_id uuid,
    "position" integer DEFAULT 0 NOT NULL,
    is_inbox boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: item_tags; Type: TABLE; Schema: app
--

CREATE TABLE app.item_tags (
    tag_id uuid NOT NULL,
    item_kind app.item_kind NOT NULL,
    item_id uuid NOT NULL,
    user_id uuid NOT NULL,
    confidence integer,
    source text DEFAULT 'user'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: player_profile; Type: TABLE; Schema: app
--

CREATE TABLE app.player_profile (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    total_xp integer DEFAULT 0 NOT NULL,
    level integer DEFAULT 1 NOT NULL,
    streak_days integer DEFAULT 0 NOT NULL,
    last_active_date_key text,
    daily_xp integer DEFAULT 0 NOT NULL,
    daily_date_key text,
    counters jsonb DEFAULT '{}'::jsonb NOT NULL,
    unlocked jsonb DEFAULT '[]'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: profiles; Type: TABLE; Schema: app
--

CREATE TABLE app.profiles (
    id uuid NOT NULL,
    email text,
    display_name text,
    system_prompt text,
    llm_config jsonb,
    encrypted_api_keys text,
    is_syncing boolean DEFAULT false NOT NULL,
    sync_started_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: quiz_attempts; Type: TABLE; Schema: app
--

CREATE TABLE app.quiz_attempts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    quiz_id uuid NOT NULL,
    answers jsonb DEFAULT '[]'::jsonb NOT NULL,
    score integer NOT NULL,
    total integer NOT NULL,
    completed_at timestamp with time zone DEFAULT now() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: quizzes; Type: TABLE; Schema: app
--

CREATE TABLE app.quizzes (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    title text NOT NULL,
    item_ids jsonb DEFAULT '[]'::jsonb NOT NULL,
    questions jsonb DEFAULT '[]'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: rabbithole_nodes; Type: TABLE; Schema: app
--

CREATE TABLE app.rabbithole_nodes (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    item_id uuid NOT NULL,
    parent_id uuid,
    anchor_text text NOT NULL,
    question text NOT NULL,
    lens text,
    title text NOT NULL,
    content text NOT NULL,
    model text,
    depth integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: rate_limits; Type: TABLE; Schema: app
--

CREATE TABLE app.rate_limits (
    user_id uuid NOT NULL,
    bucket text NOT NULL,
    count integer DEFAULT 0 NOT NULL,
    window_start timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: skills; Type: TABLE; Schema: app
--

CREATE TABLE app.skills (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    name text NOT NULL,
    slug text NOT NULL,
    domain text DEFAULT 'knowledge'::text NOT NULL,
    emoji text,
    color text,
    xp integer DEFAULT 0 NOT NULL,
    level integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: story_clusters; Type: TABLE; Schema: app
--

CREATE TABLE app.story_clusters (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    title text NOT NULL,
    url text,
    source_count integer DEFAULT 1 NOT NULL,
    article_count integer DEFAULT 1 NOT NULL,
    first_seen timestamp with time zone DEFAULT now() NOT NULL,
    last_seen timestamp with time zone DEFAULT now() NOT NULL,
    velocity real DEFAULT 0 NOT NULL,
    external_volume real DEFAULT 0 NOT NULL,
    personal_score real DEFAULT 0 NOT NULL,
    score real DEFAULT 0 NOT NULL,
    topic_id text,
    computed_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: sync_tombstones; Type: TABLE; Schema: app
--

CREATE TABLE app.sync_tombstones (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    table_name text NOT NULL,
    row_id uuid NOT NULL,
    user_id uuid NOT NULL,
    deleted_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: tags; Type: TABLE; Schema: app
--

CREATE TABLE app.tags (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    name text NOT NULL,
    slug text NOT NULL,
    color text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: thinktank_cards; Type: TABLE; Schema: app
--

CREATE TABLE app.thinktank_cards (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    deck_id uuid NOT NULL,
    "position" integer NOT NULL,
    section text NOT NULL,
    title text NOT NULL,
    body text NOT NULL,
    source_refs jsonb DEFAULT '[]'::jsonb NOT NULL,
    saved_item_id uuid,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: thinktank_concepts; Type: TABLE; Schema: app
--

CREATE TABLE app.thinktank_concepts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    slug text NOT NULL,
    name text NOT NULL,
    topic text,
    status text DEFAULT 'pending'::text NOT NULL,
    what_is_it text,
    why_it_matters text,
    real_world_example text,
    related jsonb DEFAULT '[]'::jsonb NOT NULL,
    questions jsonb DEFAULT '[]'::jsonb NOT NULL,
    familiarity text,
    viewed_at timestamp with time zone,
    view_count integer DEFAULT 0 NOT NULL,
    model text,
    token_count integer,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: thinktank_decks; Type: TABLE; Schema: app
--

CREATE TABLE app.thinktank_decks (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    topic text NOT NULL,
    title text NOT NULL,
    description text,
    status text DEFAULT 'ready'::text NOT NULL,
    pacing text DEFAULT 'free'::text NOT NULL,
    last_position integer DEFAULT 0 NOT NULL,
    model text,
    token_count integer,
    detail text DEFAULT 'standard'::text NOT NULL,
    outline jsonb,
    web_brief text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: thinktank_saved; Type: TABLE; Schema: app
--

CREATE TABLE app.thinktank_saved (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    concept_id uuid NOT NULL,
    saved_at timestamp with time zone DEFAULT now() NOT NULL,
    last_refreshed_at timestamp with time zone,
    next_refresher_at timestamp with time zone NOT NULL,
    refresher_stage integer DEFAULT 0 NOT NULL
);

--
-- Name: trending_runs; Type: TABLE; Schema: app
--

CREATE TABLE app.trending_runs (
    user_id uuid NOT NULL,
    last_run_at timestamp with time zone DEFAULT now() NOT NULL,
    clusters integer DEFAULT 0 NOT NULL,
    scored integer DEFAULT 0 NOT NULL
);

--
-- Name: trending_terms; Type: TABLE; Schema: app
--

CREATE TABLE app.trending_terms (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    term text NOT NULL,
    source text NOT NULL,
    weight real DEFAULT 0 NOT NULL,
    topic_id text,
    fetched_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: user_settings; Type: TABLE; Schema: app
--

CREATE TABLE app.user_settings (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    settings jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: xp_events; Type: TABLE; Schema: app
--

CREATE TABLE app.xp_events (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    skill_id uuid,
    source text NOT NULL,
    amount integer NOT NULL,
    ref_kind text,
    ref_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

--
-- Name: ai_jobs ai_jobs_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.ai_jobs
    ADD CONSTRAINT ai_jobs_pkey PRIMARY KEY (id);

--
-- Name: article_embeddings article_embeddings_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.article_embeddings
    ADD CONSTRAINT article_embeddings_pkey PRIMARY KEY (id);

--
-- Name: articles articles_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.articles
    ADD CONSTRAINT articles_pkey PRIMARY KEY (id);

--
-- Name: ask_memory ask_memory_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.ask_memory
    ADD CONSTRAINT ask_memory_pkey PRIMARY KEY (id);

--
-- Name: ask_messages ask_messages_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.ask_messages
    ADD CONSTRAINT ask_messages_pkey PRIMARY KEY (id);

--
-- Name: ask_threads ask_threads_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.ask_threads
    ADD CONSTRAINT ask_threads_pkey PRIMARY KEY (id);

--
-- Name: book_chapters book_chapters_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.book_chapters
    ADD CONSTRAINT book_chapters_pkey PRIMARY KEY (id);

--
-- Name: book_highlights book_highlights_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.book_highlights
    ADD CONSTRAINT book_highlights_pkey PRIMARY KEY (id);

--
-- Name: book_nav book_nav_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.book_nav
    ADD CONSTRAINT book_nav_pkey PRIMARY KEY (id);

--
-- Name: book_reading_state book_reading_state_user_id_document_id_pk; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.book_reading_state
    ADD CONSTRAINT book_reading_state_user_id_document_id_pk PRIMARY KEY (user_id, document_id);

--
-- Name: brief_feedback brief_feedback_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.brief_feedback
    ADD CONSTRAINT brief_feedback_pkey PRIMARY KEY (id);

--
-- Name: daily_briefs daily_briefs_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.daily_briefs
    ADD CONSTRAINT daily_briefs_pkey PRIMARY KEY (user_id);

--
-- Name: directory_flashcards directory_flashcards_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_flashcards
    ADD CONSTRAINT directory_flashcards_pkey PRIMARY KEY (id);

--
-- Name: directory_folders directory_folders_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_folders
    ADD CONSTRAINT directory_folders_pkey PRIMARY KEY (id);

--
-- Name: directory_items directory_items_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_items
    ADD CONSTRAINT directory_items_pkey PRIMARY KEY (id);

--
-- Name: directory_links directory_links_source_item_id_target_item_id_pk; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_links
    ADD CONSTRAINT directory_links_source_item_id_target_item_id_pk PRIMARY KEY (source_item_id, target_item_id);

--
-- Name: directory_tasks directory_tasks_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_tasks
    ADD CONSTRAINT directory_tasks_pkey PRIMARY KEY (id);

--
-- Name: document_chunks document_chunks_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.document_chunks
    ADD CONSTRAINT document_chunks_pkey PRIMARY KEY (id);

--
-- Name: documents documents_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (id);

--
-- Name: external_stories external_stories_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.external_stories
    ADD CONSTRAINT external_stories_pkey PRIMARY KEY (id);

--
-- Name: feeds feeds_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.feeds
    ADD CONSTRAINT feeds_pkey PRIMARY KEY (id);

--
-- Name: folders folders_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.folders
    ADD CONSTRAINT folders_pkey PRIMARY KEY (id);

--
-- Name: item_tags item_tags_tag_id_item_kind_item_id_pk; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.item_tags
    ADD CONSTRAINT item_tags_tag_id_item_kind_item_id_pk PRIMARY KEY (tag_id, item_kind, item_id);

--
-- Name: player_profile player_profile_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.player_profile
    ADD CONSTRAINT player_profile_pkey PRIMARY KEY (id);

--
-- Name: profiles profiles_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.profiles
    ADD CONSTRAINT profiles_pkey PRIMARY KEY (id);

--
-- Name: quiz_attempts quiz_attempts_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.quiz_attempts
    ADD CONSTRAINT quiz_attempts_pkey PRIMARY KEY (id);

--
-- Name: quizzes quizzes_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.quizzes
    ADD CONSTRAINT quizzes_pkey PRIMARY KEY (id);

--
-- Name: rabbithole_nodes rabbithole_nodes_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.rabbithole_nodes
    ADD CONSTRAINT rabbithole_nodes_pkey PRIMARY KEY (id);

--
-- Name: rate_limits rate_limits_user_id_bucket_pk; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.rate_limits
    ADD CONSTRAINT rate_limits_user_id_bucket_pk PRIMARY KEY (user_id, bucket);

--
-- Name: skills skills_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.skills
    ADD CONSTRAINT skills_pkey PRIMARY KEY (id);

--
-- Name: story_clusters story_clusters_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.story_clusters
    ADD CONSTRAINT story_clusters_pkey PRIMARY KEY (id);

--
-- Name: sync_tombstones sync_tombstones_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.sync_tombstones
    ADD CONSTRAINT sync_tombstones_pkey PRIMARY KEY (id);

--
-- Name: tags tags_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.tags
    ADD CONSTRAINT tags_pkey PRIMARY KEY (id);

--
-- Name: thinktank_cards thinktank_cards_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.thinktank_cards
    ADD CONSTRAINT thinktank_cards_pkey PRIMARY KEY (id);

--
-- Name: thinktank_concepts thinktank_concepts_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.thinktank_concepts
    ADD CONSTRAINT thinktank_concepts_pkey PRIMARY KEY (id);

--
-- Name: thinktank_decks thinktank_decks_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.thinktank_decks
    ADD CONSTRAINT thinktank_decks_pkey PRIMARY KEY (id);

--
-- Name: thinktank_saved thinktank_saved_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.thinktank_saved
    ADD CONSTRAINT thinktank_saved_pkey PRIMARY KEY (id);

--
-- Name: trending_runs trending_runs_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.trending_runs
    ADD CONSTRAINT trending_runs_pkey PRIMARY KEY (user_id);

--
-- Name: trending_terms trending_terms_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.trending_terms
    ADD CONSTRAINT trending_terms_pkey PRIMARY KEY (id);

--
-- Name: user_settings user_settings_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.user_settings
    ADD CONSTRAINT user_settings_pkey PRIMARY KEY (id);

--
-- Name: xp_events xp_events_pkey; Type: CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.xp_events
    ADD CONSTRAINT xp_events_pkey PRIMARY KEY (id);

--
-- Name: ai_jobs_user_created_idx; Type: INDEX; Schema: app
--

CREATE INDEX ai_jobs_user_created_idx ON app.ai_jobs USING btree (user_id, created_at DESC NULLS LAST);

--
-- Name: article_chunk_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX article_chunk_unique ON app.article_embeddings USING btree (article_id, chunk_index);

--
-- Name: article_embeddings_user_idx; Type: INDEX; Schema: app
--

CREATE INDEX article_embeddings_user_idx ON app.article_embeddings USING btree (user_id);

--
-- Name: articles_cluster_idx; Type: INDEX; Schema: app
--

CREATE INDEX articles_cluster_idx ON app.articles USING btree (cluster_id);

--
-- Name: articles_feed_guid_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX articles_feed_guid_unique ON app.articles USING btree (feed_id, guid);

--
-- Name: articles_feed_status_pub_idx; Type: INDEX; Schema: app
--

CREATE INDEX articles_feed_status_pub_idx ON app.articles USING btree (feed_id, read_status, publish_date DESC NULLS LAST);

--
-- Name: articles_feed_status_trend_idx; Type: INDEX; Schema: app
--

CREATE INDEX articles_feed_status_trend_idx ON app.articles USING btree (feed_id, read_status, trend_score DESC NULLS LAST, publish_date DESC NULLS LAST, id DESC NULLS LAST);

--
-- Name: articles_folder_status_pub_idx; Type: INDEX; Schema: app
--

CREATE INDEX articles_folder_status_pub_idx ON app.articles USING btree (folder_id, read_status, publish_date DESC NULLS LAST);

--
-- Name: articles_folder_status_trend_idx; Type: INDEX; Schema: app
--

CREATE INDEX articles_folder_status_trend_idx ON app.articles USING btree (folder_id, read_status, trend_score DESC NULLS LAST, publish_date DESC NULLS LAST, id DESC NULLS LAST);

--
-- Name: articles_retention_idx; Type: INDEX; Schema: app
--

CREATE INDEX articles_retention_idx ON app.articles USING btree (read_status, created_at) WHERE ((NOT starred) AND (NOT read_later));

--
-- Name: articles_user_pub_idx; Type: INDEX; Schema: app
--

CREATE INDEX articles_user_pub_idx ON app.articles USING btree (user_id, publish_date DESC NULLS LAST, id DESC NULLS LAST);

--
-- Name: articles_user_readlater_idx; Type: INDEX; Schema: app
--

CREATE INDEX articles_user_readlater_idx ON app.articles USING btree (user_id, publish_date DESC NULLS LAST) WHERE read_later;

--
-- Name: articles_user_starred_idx; Type: INDEX; Schema: app
--

CREATE INDEX articles_user_starred_idx ON app.articles USING btree (user_id, publish_date DESC NULLS LAST) WHERE starred;

--
-- Name: articles_user_status_idx; Type: INDEX; Schema: app
--

CREATE INDEX articles_user_status_idx ON app.articles USING btree (user_id, read_status, publish_date);

--
-- Name: articles_user_trend_idx; Type: INDEX; Schema: app
--

CREATE INDEX articles_user_trend_idx ON app.articles USING btree (user_id, read_status, trend_score DESC NULLS LAST, publish_date DESC NULLS LAST);

--
-- Name: articles_user_updated_idx; Type: INDEX; Schema: app
--

CREATE INDEX articles_user_updated_idx ON app.articles USING btree (user_id, updated_at);

--
-- Name: ask_memory_user_idx; Type: INDEX; Schema: app
--

CREATE INDEX ask_memory_user_idx ON app.ask_memory USING btree (user_id, created_at DESC NULLS LAST);

--
-- Name: ask_messages_thread_idx; Type: INDEX; Schema: app
--

CREATE INDEX ask_messages_thread_idx ON app.ask_messages USING btree (thread_id, created_at);

--
-- Name: ask_threads_user_updated_idx; Type: INDEX; Schema: app
--

CREATE INDEX ask_threads_user_updated_idx ON app.ask_threads USING btree (user_id, updated_at DESC NULLS LAST);

--
-- Name: book_chapters_doc_idx_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX book_chapters_doc_idx_unique ON app.book_chapters USING btree (document_id, idx);

--
-- Name: book_chapters_user_idx; Type: INDEX; Schema: app
--

CREATE INDEX book_chapters_user_idx ON app.book_chapters USING btree (user_id);

--
-- Name: book_highlights_chapter_idx; Type: INDEX; Schema: app
--

CREATE INDEX book_highlights_chapter_idx ON app.book_highlights USING btree (document_id, user_id, chapter_idx, start_offset);

--
-- Name: book_highlights_user_idx; Type: INDEX; Schema: app
--

CREATE INDEX book_highlights_user_idx ON app.book_highlights USING btree (user_id, created_at);

--
-- Name: book_nav_doc_idx_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX book_nav_doc_idx_unique ON app.book_nav USING btree (document_id, idx);

--
-- Name: book_nav_user_idx; Type: INDEX; Schema: app
--

CREATE INDEX book_nav_user_idx ON app.book_nav USING btree (user_id);

--
-- Name: book_reading_state_finished_idx; Type: INDEX; Schema: app
--

CREATE INDEX book_reading_state_finished_idx ON app.book_reading_state USING btree (user_id, finished_at DESC) WHERE (finished_at IS NOT NULL);

--
-- Name: book_reading_state_user_idx; Type: INDEX; Schema: app
--

CREATE INDEX book_reading_state_user_idx ON app.book_reading_state USING btree (user_id, updated_at);

--
-- Name: brief_feedback_user_created_idx; Type: INDEX; Schema: app
--

CREATE INDEX brief_feedback_user_created_idx ON app.brief_feedback USING btree (user_id, created_at DESC NULLS LAST);

--
-- Name: directory_flashcards_due_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_flashcards_due_idx ON app.directory_flashcards USING btree (user_id, due_date);

--
-- Name: directory_flashcards_item_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_flashcards_item_idx ON app.directory_flashcards USING btree (item_id);

--
-- Name: directory_flashcards_lapses_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_flashcards_lapses_idx ON app.directory_flashcards USING btree (user_id, lapses DESC);

--
-- Name: directory_folders_user_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_folders_user_idx ON app.directory_folders USING btree (user_id);

--
-- Name: directory_folders_user_name_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX directory_folders_user_name_unique ON app.directory_folders USING btree (user_id, name);

--
-- Name: directory_items_article_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_items_article_idx ON app.directory_items USING btree (article_id);

--
-- Name: directory_items_document_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_items_document_idx ON app.directory_items USING btree (document_id);

--
-- Name: directory_items_embedding_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_items_embedding_idx ON app.directory_items USING hnsw (embedding public.halfvec_cosine_ops);

--
-- Name: directory_items_folder_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_items_folder_idx ON app.directory_items USING btree (folder_id);

--
-- Name: directory_items_folder_updated_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_items_folder_updated_idx ON app.directory_items USING btree (folder_id, updated_at DESC NULLS LAST);

--
-- Name: directory_items_reading_status_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_items_reading_status_idx ON app.directory_items USING btree (user_id, reading_status, updated_at);

--
-- Name: directory_items_tsv_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_items_tsv_idx ON app.directory_items USING gin (content_tsv);

--
-- Name: directory_items_unembedded_note_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_items_unembedded_note_idx ON app.directory_items USING btree (user_id) WHERE ((kind = 'user_note'::app.directory_item_kind) AND (embedding IS NULL));

--
-- Name: directory_items_unsorted_updated_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_items_unsorted_updated_idx ON app.directory_items USING btree (user_id, updated_at DESC NULLS LAST) WHERE (folder_id IS NULL);

--
-- Name: directory_items_user_folder_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_items_user_folder_idx ON app.directory_items USING btree (user_id, folder_id);

--
-- Name: directory_items_user_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_items_user_idx ON app.directory_items USING btree (user_id, kind, updated_at);

--
-- Name: directory_items_user_updated_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_items_user_updated_idx ON app.directory_items USING btree (user_id, updated_at DESC NULLS LAST, id DESC NULLS LAST);

--
-- Name: directory_links_target_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_links_target_idx ON app.directory_links USING btree (target_item_id);

--
-- Name: directory_links_user_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_links_user_idx ON app.directory_links USING btree (user_id);

--
-- Name: directory_tasks_item_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_tasks_item_idx ON app.directory_tasks USING btree (item_id);

--
-- Name: directory_tasks_user_idx; Type: INDEX; Schema: app
--

CREATE INDEX directory_tasks_user_idx ON app.directory_tasks USING btree (user_id, done, due_date);

--
-- Name: doc_chunk_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX doc_chunk_unique ON app.document_chunks USING btree (document_id, chunk_index);

--
-- Name: document_chunks_chapter_idx; Type: INDEX; Schema: app
--

CREATE INDEX document_chunks_chapter_idx ON app.document_chunks USING btree (document_id, chapter_index) WHERE (chapter_index IS NOT NULL);

--
-- Name: document_chunks_embedding_idx; Type: INDEX; Schema: app
--

CREATE INDEX document_chunks_embedding_idx ON app.document_chunks USING hnsw (embedding public.halfvec_cosine_ops);

--
-- Name: document_chunks_unembedded_idx; Type: INDEX; Schema: app
--

CREATE INDEX document_chunks_unembedded_idx ON app.document_chunks USING btree (document_id) WHERE (embedding IS NULL);

--
-- Name: document_chunks_user_idx; Type: INDEX; Schema: app
--

CREATE INDEX document_chunks_user_idx ON app.document_chunks USING btree (user_id);

--
-- Name: documents_folder_idx; Type: INDEX; Schema: app
--

CREATE INDEX documents_folder_idx ON app.documents USING btree (folder_id);

--
-- Name: documents_user_idx; Type: INDEX; Schema: app
--

CREATE INDEX documents_user_idx ON app.documents USING btree (user_id);

--
-- Name: external_stories_fetched_idx; Type: INDEX; Schema: app
--

CREATE INDEX external_stories_fetched_idx ON app.external_stories USING btree (fetched_at DESC NULLS LAST, volume DESC NULLS LAST);

--
-- Name: external_stories_topic_idx; Type: INDEX; Schema: app
--

CREATE INDEX external_stories_topic_idx ON app.external_stories USING btree (topic_id, volume DESC NULLS LAST);

--
-- Name: external_stories_url_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX external_stories_url_unique ON app.external_stories USING btree (url);

--
-- Name: feeds_folder_idx; Type: INDEX; Schema: app
--

CREATE INDEX feeds_folder_idx ON app.feeds USING btree (folder_id);

--
-- Name: feeds_user_url_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX feeds_user_url_unique ON app.feeds USING btree (user_id, url);

--
-- Name: folders_user_idx; Type: INDEX; Schema: app
--

CREATE INDEX folders_user_idx ON app.folders USING btree (user_id);

--
-- Name: folders_user_name_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX folders_user_name_unique ON app.folders USING btree (user_id, name);

--
-- Name: item_tags_item_idx; Type: INDEX; Schema: app
--

CREATE INDEX item_tags_item_idx ON app.item_tags USING btree (item_kind, item_id);

--
-- Name: item_tags_user_idx; Type: INDEX; Schema: app
--

CREATE INDEX item_tags_user_idx ON app.item_tags USING btree (user_id);

--
-- Name: item_tags_user_kind_tag_idx; Type: INDEX; Schema: app
--

CREATE INDEX item_tags_user_kind_tag_idx ON app.item_tags USING btree (user_id, item_kind, tag_id, item_id);

--
-- Name: player_profile_user_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX player_profile_user_unique ON app.player_profile USING btree (user_id);

--
-- Name: quiz_attempts_quiz_idx; Type: INDEX; Schema: app
--

CREATE INDEX quiz_attempts_quiz_idx ON app.quiz_attempts USING btree (quiz_id, completed_at);

--
-- Name: quiz_attempts_user_updated_idx; Type: INDEX; Schema: app
--

CREATE INDEX quiz_attempts_user_updated_idx ON app.quiz_attempts USING btree (user_id, updated_at);

--
-- Name: quizzes_user_updated_idx; Type: INDEX; Schema: app
--

CREATE INDEX quizzes_user_updated_idx ON app.quizzes USING btree (user_id, updated_at);

--
-- Name: rabbithole_nodes_item_idx; Type: INDEX; Schema: app
--

CREATE INDEX rabbithole_nodes_item_idx ON app.rabbithole_nodes USING btree (item_id, created_at);

--
-- Name: rabbithole_nodes_parent_idx; Type: INDEX; Schema: app
--

CREATE INDEX rabbithole_nodes_parent_idx ON app.rabbithole_nodes USING btree (parent_id);

--
-- Name: rabbithole_nodes_user_updated_idx; Type: INDEX; Schema: app
--

CREATE INDEX rabbithole_nodes_user_updated_idx ON app.rabbithole_nodes USING btree (user_id, updated_at);

--
-- Name: skills_user_domain_slug_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX skills_user_domain_slug_unique ON app.skills USING btree (user_id, domain, slug);

--
-- Name: skills_user_idx; Type: INDEX; Schema: app
--

CREATE INDEX skills_user_idx ON app.skills USING btree (user_id);

--
-- Name: story_clusters_user_score_idx; Type: INDEX; Schema: app
--

CREATE INDEX story_clusters_user_score_idx ON app.story_clusters USING btree (user_id, score DESC NULLS LAST);

--
-- Name: story_clusters_user_seen_idx; Type: INDEX; Schema: app
--

CREATE INDEX story_clusters_user_seen_idx ON app.story_clusters USING btree (user_id, last_seen DESC NULLS LAST);

--
-- Name: sync_tombstones_user_deleted_idx; Type: INDEX; Schema: app
--

CREATE INDEX sync_tombstones_user_deleted_idx ON app.sync_tombstones USING btree (user_id, deleted_at);

--
-- Name: tags_user_slug_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX tags_user_slug_unique ON app.tags USING btree (user_id, slug);

--
-- Name: thinktank_cards_deck_position_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX thinktank_cards_deck_position_unique ON app.thinktank_cards USING btree (deck_id, "position");

--
-- Name: thinktank_cards_user_updated_idx; Type: INDEX; Schema: app
--

CREATE INDEX thinktank_cards_user_updated_idx ON app.thinktank_cards USING btree (user_id, updated_at);

--
-- Name: thinktank_concepts_user_slug_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX thinktank_concepts_user_slug_unique ON app.thinktank_concepts USING btree (user_id, slug);

--
-- Name: thinktank_concepts_user_topic_idx; Type: INDEX; Schema: app
--

CREATE INDEX thinktank_concepts_user_topic_idx ON app.thinktank_concepts USING btree (user_id, topic);

--
-- Name: thinktank_concepts_user_viewed_idx; Type: INDEX; Schema: app
--

CREATE INDEX thinktank_concepts_user_viewed_idx ON app.thinktank_concepts USING btree (user_id, viewed_at DESC NULLS LAST);

--
-- Name: thinktank_decks_user_created_idx; Type: INDEX; Schema: app
--

CREATE INDEX thinktank_decks_user_created_idx ON app.thinktank_decks USING btree (user_id, created_at DESC NULLS LAST);

--
-- Name: thinktank_decks_user_updated_idx; Type: INDEX; Schema: app
--

CREATE INDEX thinktank_decks_user_updated_idx ON app.thinktank_decks USING btree (user_id, updated_at);

--
-- Name: thinktank_saved_due_idx; Type: INDEX; Schema: app
--

CREATE INDEX thinktank_saved_due_idx ON app.thinktank_saved USING btree (user_id, next_refresher_at);

--
-- Name: thinktank_saved_user_concept_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX thinktank_saved_user_concept_unique ON app.thinktank_saved USING btree (user_id, concept_id);

--
-- Name: trending_terms_fetched_idx; Type: INDEX; Schema: app
--

CREATE INDEX trending_terms_fetched_idx ON app.trending_terms USING btree (fetched_at DESC NULLS LAST);

--
-- Name: trending_terms_term_source_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX trending_terms_term_source_unique ON app.trending_terms USING btree (term, source);

--
-- Name: user_settings_user_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX user_settings_user_unique ON app.user_settings USING btree (user_id);

--
-- Name: xp_events_feed_idx; Type: INDEX; Schema: app
--

CREATE INDEX xp_events_feed_idx ON app.xp_events USING btree (user_id, created_at DESC NULLS LAST);

--
-- Name: xp_events_ref_unique; Type: INDEX; Schema: app
--

CREATE UNIQUE INDEX xp_events_ref_unique ON app.xp_events USING btree (user_id, source, ref_kind, ref_id) WHERE (ref_id IS NOT NULL);

--
-- Name: articles sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.articles FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: directory_flashcards sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.directory_flashcards FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: directory_folders sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.directory_folders FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: directory_items sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.directory_items FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: document_chunks sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.document_chunks FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: documents sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.documents FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: feeds sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.feeds FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: folders sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.folders FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: player_profile sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.player_profile FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: quiz_attempts sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.quiz_attempts FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: quizzes sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.quizzes FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: rabbithole_nodes sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.rabbithole_nodes FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: skills sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.skills FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: tags sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.tags FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: thinktank_cards sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.thinktank_cards FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: thinktank_decks sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.thinktank_decks FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: user_settings sync_tomb; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_tomb AFTER DELETE ON app.user_settings FOR EACH ROW EXECUTE FUNCTION app.sync_record_tombstone();

--
-- Name: articles sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.articles FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: directory_flashcards sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.directory_flashcards FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: directory_folders sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.directory_folders FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: directory_items sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.directory_items FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: document_chunks sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.document_chunks FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: documents sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.documents FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: feeds sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.feeds FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: folders sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.folders FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: item_tags sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.item_tags FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: player_profile sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.player_profile FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: profiles sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.profiles FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: quiz_attempts sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.quiz_attempts FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: quizzes sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.quizzes FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: rabbithole_nodes sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.rabbithole_nodes FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: skills sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.skills FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: tags sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.tags FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: thinktank_cards sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.thinktank_cards FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: thinktank_decks sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.thinktank_decks FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: user_settings sync_touch; Type: TRIGGER; Schema: app
--

CREATE TRIGGER sync_touch BEFORE UPDATE ON app.user_settings FOR EACH ROW EXECUTE FUNCTION app.sync_touch_updated_at();

--
-- Name: ai_jobs ai_jobs_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.ai_jobs
    ADD CONSTRAINT ai_jobs_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: article_embeddings article_embeddings_article_id_articles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.article_embeddings
    ADD CONSTRAINT article_embeddings_article_id_articles_id_fk FOREIGN KEY (article_id) REFERENCES app.articles(id) ON DELETE CASCADE;

--
-- Name: article_embeddings article_embeddings_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.article_embeddings
    ADD CONSTRAINT article_embeddings_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: articles articles_feed_id_feeds_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.articles
    ADD CONSTRAINT articles_feed_id_feeds_id_fk FOREIGN KEY (feed_id) REFERENCES app.feeds(id) ON DELETE CASCADE;

--
-- Name: articles articles_folder_id_folders_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.articles
    ADD CONSTRAINT articles_folder_id_folders_id_fk FOREIGN KEY (folder_id) REFERENCES app.folders(id) ON DELETE SET NULL;

--
-- Name: articles articles_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.articles
    ADD CONSTRAINT articles_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: ask_memory ask_memory_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.ask_memory
    ADD CONSTRAINT ask_memory_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: ask_messages ask_messages_thread_id_ask_threads_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.ask_messages
    ADD CONSTRAINT ask_messages_thread_id_ask_threads_id_fk FOREIGN KEY (thread_id) REFERENCES app.ask_threads(id) ON DELETE CASCADE;

--
-- Name: ask_messages ask_messages_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.ask_messages
    ADD CONSTRAINT ask_messages_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: ask_threads ask_threads_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.ask_threads
    ADD CONSTRAINT ask_threads_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: book_chapters book_chapters_document_id_documents_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.book_chapters
    ADD CONSTRAINT book_chapters_document_id_documents_id_fk FOREIGN KEY (document_id) REFERENCES app.documents(id) ON DELETE CASCADE;

--
-- Name: book_chapters book_chapters_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.book_chapters
    ADD CONSTRAINT book_chapters_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: book_highlights book_highlights_document_id_documents_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.book_highlights
    ADD CONSTRAINT book_highlights_document_id_documents_id_fk FOREIGN KEY (document_id) REFERENCES app.documents(id) ON DELETE CASCADE;

--
-- Name: book_highlights book_highlights_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.book_highlights
    ADD CONSTRAINT book_highlights_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: book_nav book_nav_document_id_documents_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.book_nav
    ADD CONSTRAINT book_nav_document_id_documents_id_fk FOREIGN KEY (document_id) REFERENCES app.documents(id) ON DELETE CASCADE;

--
-- Name: book_nav book_nav_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.book_nav
    ADD CONSTRAINT book_nav_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: book_reading_state book_reading_state_document_id_documents_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.book_reading_state
    ADD CONSTRAINT book_reading_state_document_id_documents_id_fk FOREIGN KEY (document_id) REFERENCES app.documents(id) ON DELETE CASCADE;

--
-- Name: book_reading_state book_reading_state_highlights_note_id_directory_items_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.book_reading_state
    ADD CONSTRAINT book_reading_state_highlights_note_id_directory_items_id_fk FOREIGN KEY (highlights_note_id) REFERENCES app.directory_items(id) ON DELETE SET NULL;

--
-- Name: book_reading_state book_reading_state_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.book_reading_state
    ADD CONSTRAINT book_reading_state_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: brief_feedback brief_feedback_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.brief_feedback
    ADD CONSTRAINT brief_feedback_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: daily_briefs daily_briefs_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.daily_briefs
    ADD CONSTRAINT daily_briefs_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: directory_flashcards directory_flashcards_item_id_directory_items_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_flashcards
    ADD CONSTRAINT directory_flashcards_item_id_directory_items_id_fk FOREIGN KEY (item_id) REFERENCES app.directory_items(id) ON DELETE SET NULL;

--
-- Name: directory_flashcards directory_flashcards_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_flashcards
    ADD CONSTRAINT directory_flashcards_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: directory_folders directory_folders_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_folders
    ADD CONSTRAINT directory_folders_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: directory_items directory_items_article_id_articles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_items
    ADD CONSTRAINT directory_items_article_id_articles_id_fk FOREIGN KEY (article_id) REFERENCES app.articles(id) ON DELETE SET NULL;

--
-- Name: directory_items directory_items_document_id_documents_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_items
    ADD CONSTRAINT directory_items_document_id_documents_id_fk FOREIGN KEY (document_id) REFERENCES app.documents(id) ON DELETE SET NULL;

--
-- Name: directory_items directory_items_folder_id_directory_folders_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_items
    ADD CONSTRAINT directory_items_folder_id_directory_folders_id_fk FOREIGN KEY (folder_id) REFERENCES app.directory_folders(id) ON DELETE SET NULL;

--
-- Name: directory_items directory_items_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_items
    ADD CONSTRAINT directory_items_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: directory_links directory_links_source_item_id_directory_items_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_links
    ADD CONSTRAINT directory_links_source_item_id_directory_items_id_fk FOREIGN KEY (source_item_id) REFERENCES app.directory_items(id) ON DELETE CASCADE;

--
-- Name: directory_links directory_links_target_item_id_directory_items_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_links
    ADD CONSTRAINT directory_links_target_item_id_directory_items_id_fk FOREIGN KEY (target_item_id) REFERENCES app.directory_items(id) ON DELETE CASCADE;

--
-- Name: directory_links directory_links_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_links
    ADD CONSTRAINT directory_links_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: directory_tasks directory_tasks_item_id_directory_items_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_tasks
    ADD CONSTRAINT directory_tasks_item_id_directory_items_id_fk FOREIGN KEY (item_id) REFERENCES app.directory_items(id) ON DELETE CASCADE;

--
-- Name: directory_tasks directory_tasks_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.directory_tasks
    ADD CONSTRAINT directory_tasks_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: document_chunks document_chunks_document_id_documents_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.document_chunks
    ADD CONSTRAINT document_chunks_document_id_documents_id_fk FOREIGN KEY (document_id) REFERENCES app.documents(id) ON DELETE CASCADE;

--
-- Name: document_chunks document_chunks_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.document_chunks
    ADD CONSTRAINT document_chunks_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: documents documents_folder_id_folders_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.documents
    ADD CONSTRAINT documents_folder_id_folders_id_fk FOREIGN KEY (folder_id) REFERENCES app.folders(id) ON DELETE SET NULL;

--
-- Name: documents documents_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.documents
    ADD CONSTRAINT documents_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: feeds feeds_folder_id_folders_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.feeds
    ADD CONSTRAINT feeds_folder_id_folders_id_fk FOREIGN KEY (folder_id) REFERENCES app.folders(id) ON DELETE SET NULL;

--
-- Name: feeds feeds_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.feeds
    ADD CONSTRAINT feeds_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: folders folders_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.folders
    ADD CONSTRAINT folders_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: item_tags item_tags_tag_id_tags_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.item_tags
    ADD CONSTRAINT item_tags_tag_id_tags_id_fk FOREIGN KEY (tag_id) REFERENCES app.tags(id) ON DELETE CASCADE;

--
-- Name: item_tags item_tags_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.item_tags
    ADD CONSTRAINT item_tags_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: player_profile player_profile_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.player_profile
    ADD CONSTRAINT player_profile_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: quiz_attempts quiz_attempts_quiz_id_quizzes_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.quiz_attempts
    ADD CONSTRAINT quiz_attempts_quiz_id_quizzes_id_fk FOREIGN KEY (quiz_id) REFERENCES app.quizzes(id) ON DELETE CASCADE;

--
-- Name: quiz_attempts quiz_attempts_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.quiz_attempts
    ADD CONSTRAINT quiz_attempts_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: quizzes quizzes_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.quizzes
    ADD CONSTRAINT quizzes_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: rabbithole_nodes rabbithole_nodes_item_id_directory_items_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.rabbithole_nodes
    ADD CONSTRAINT rabbithole_nodes_item_id_directory_items_id_fk FOREIGN KEY (item_id) REFERENCES app.directory_items(id) ON DELETE CASCADE;

--
-- Name: rabbithole_nodes rabbithole_nodes_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.rabbithole_nodes
    ADD CONSTRAINT rabbithole_nodes_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: rate_limits rate_limits_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.rate_limits
    ADD CONSTRAINT rate_limits_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: skills skills_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.skills
    ADD CONSTRAINT skills_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: story_clusters story_clusters_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.story_clusters
    ADD CONSTRAINT story_clusters_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: tags tags_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.tags
    ADD CONSTRAINT tags_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: thinktank_cards thinktank_cards_deck_id_thinktank_decks_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.thinktank_cards
    ADD CONSTRAINT thinktank_cards_deck_id_thinktank_decks_id_fk FOREIGN KEY (deck_id) REFERENCES app.thinktank_decks(id) ON DELETE CASCADE;

--
-- Name: thinktank_cards thinktank_cards_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.thinktank_cards
    ADD CONSTRAINT thinktank_cards_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: thinktank_concepts thinktank_concepts_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.thinktank_concepts
    ADD CONSTRAINT thinktank_concepts_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: thinktank_decks thinktank_decks_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.thinktank_decks
    ADD CONSTRAINT thinktank_decks_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: thinktank_saved thinktank_saved_concept_id_thinktank_concepts_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.thinktank_saved
    ADD CONSTRAINT thinktank_saved_concept_id_thinktank_concepts_id_fk FOREIGN KEY (concept_id) REFERENCES app.thinktank_concepts(id) ON DELETE CASCADE;

--
-- Name: thinktank_saved thinktank_saved_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.thinktank_saved
    ADD CONSTRAINT thinktank_saved_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: trending_runs trending_runs_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.trending_runs
    ADD CONSTRAINT trending_runs_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: user_settings user_settings_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.user_settings
    ADD CONSTRAINT user_settings_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

--
-- Name: xp_events xp_events_skill_id_skills_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.xp_events
    ADD CONSTRAINT xp_events_skill_id_skills_id_fk FOREIGN KEY (skill_id) REFERENCES app.skills(id) ON DELETE SET NULL;

--
-- Name: xp_events xp_events_user_id_profiles_id_fk; Type: FK CONSTRAINT; Schema: app
--

ALTER TABLE ONLY app.xp_events
    ADD CONSTRAINT xp_events_user_id_profiles_id_fk FOREIGN KEY (user_id) REFERENCES app.profiles(id) ON DELETE CASCADE;

