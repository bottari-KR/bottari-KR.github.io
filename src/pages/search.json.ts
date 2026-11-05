import type { APIRoute } from 'astro';
import { getPublishedPosts, postHref } from '../lib/posts';

// 검색 색인 — ruby-kim.github.io 의 search.xml(hexo-generator-search) 에 해당. 글마다 제목·주소·날짜·본문 평문.
// 빌드 때 한 번 만들어 /search.json 으로 나가고, 검색 모달(src/components/Search.astro)이 처음 열릴 때 받는다.
// 본문은 코드 블록·그림·HTML·마크다운 기호를 벗긴 평문 — 검색 발췌에 그대로 쓴다.
function toPlain(md: string | undefined): string {
  if (!md) return '';
  return md
    .replace(/```[\s\S]*?```/g, ' ')
    .replace(/<!--[\s\S]*?-->/g, ' ')
    .replace(/!\[[^\]]*\]\([^)]*\)/g, ' ')
    .replace(/\[([^\]]*)\]\([^)]*\)/g, '$1')
    .replace(/<[^>]+>/g, ' ')
    .replace(/^#{1,6}\s+/gm, '')
    .replace(/^\s*(?:[-*+]|\d+\.)\s+/gm, '')
    .replace(/^\s*>\s?/gm, '')
    .replace(/[*_~`|]+/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

export const GET: APIRoute = async () => {
  const posts = await getPublishedPosts();
  const entries = posts.map((p) => ({
    title: p.data.title,
    url: postHref(p),
    date: p.data.pubDate.toISOString().slice(0, 10),
    content: toPlain(p.body),
  }));
  return new Response(JSON.stringify(entries), {
    headers: { 'Content-Type': 'application/json; charset=utf-8' },
  });
};
