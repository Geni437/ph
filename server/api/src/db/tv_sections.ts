import { pool } from './pool.js';

export interface TvSection {
  id: string;
  name: string;
  sort_order: number;
  created_at: string;
  item_count: number;
}

const WITH_COUNT = `select s.*, (select count(*)::int from media_items m where m.section_id = s.id) as item_count
                    from tv_sections s`;

export async function listTvSections(): Promise<TvSection[]> {
  const { rows } = await pool.query<TvSection>(`${WITH_COUNT} order by s.sort_order, s.created_at`);
  return rows;
}

export async function getTvSection(id: string): Promise<TvSection | null> {
  const { rows } = await pool.query<TvSection>(`${WITH_COUNT} where s.id = $1`, [id]);
  return rows[0] ?? null;
}

/** Appends a section after the last one. */
export async function createTvSection(name: string): Promise<TvSection> {
  const { rows } = await pool.query<{ id: string }>(
    `insert into tv_sections (name, sort_order)
     values ($1, (select coalesce(max(sort_order), 0) + 1 from tv_sections))
     returning id`,
    [name],
  );
  return (await getTvSection(rows[0].id))!;
}

export async function renameTvSection(id: string, name: string): Promise<TvSection | null> {
  await pool.query(`update tv_sections set name = $2 where id = $1`, [id, name]);
  return getTvSection(id);
}

/** Sets the sections' order to their position in `ids`. */
export async function setTvSectionOrder(ids: string[]): Promise<void> {
  await pool.query(
    `update tv_sections s set sort_order = o.position
     from unnest($1::uuid[]) with ordinality as o(id, position)
     where s.id = o.id`,
    [ids],
  );
}

/** 'deleted', 'missing', or 'not-empty' when videos still belong to it. */
export async function deleteTvSection(id: string): Promise<'deleted' | 'missing' | 'not-empty'> {
  const section = await getTvSection(id);
  if (!section) return 'missing';
  if (section.item_count > 0) return 'not-empty';
  await pool.query(`delete from tv_sections where id = $1`, [id]);
  return 'deleted';
}

/** The order a video gets when it joins the end of a section. */
export async function nextOrderInSection(sectionId: string): Promise<number> {
  const { rows } = await pool.query<{ next: number }>(
    `select coalesce(max(sort_order), 0) + 1 as next from media_items where section_id = $1`,
    [sectionId],
  );
  return rows[0].next;
}
