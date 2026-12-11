// 모든 SKILL.md의 프런트매터를 스킬 설치 도구(`npx skills`)와 같은 `yaml` 파서로
// 검사해, 설치 시 건너뛰어질 스킬을 미리 잡아낸다.
//
// mattpocock/skills의 scripts/check-frontmatter.mjs를 바탕으로 수정했다.
// 원본: https://github.com/mattpocock/skills/blob/main/scripts/check-frontmatter.mjs
// Copyright (c) 2026 Matt Pocock
// MIT License: https://github.com/mattpocock/skills/blob/main/LICENSE
import { readFileSync, readdirSync, existsSync } from "node:fs";
import { basename, dirname, join, relative } from "node:path";
import { fileURLToPath } from "node:url";
import { parseDocument } from "yaml";

const root = fileURLToPath(new URL("..", import.meta.url));
const NAME_PATTERN = /^[a-z0-9]+(-[a-z0-9]+)*$/;

function* skillFiles(dir) {
  if (!existsSync(dir)) return;
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const path = join(dir, entry.name);
    if (entry.isDirectory()) yield* skillFiles(path);
    else if (entry.name === "SKILL.md") yield path;
  }
}

const failures = [];
const files = [
  ...skillFiles(join(root, "skills")),
  ...skillFiles(join(root, ".agents", "skills")),
];

for (const file of files) {
  const where = relative(root, file);
  const raw = readFileSync(file, "utf8");
  if (raw.charCodeAt(0) === 0xfeff) {
    failures.push(`${where}: UTF-8 BOM이 있습니다`);
    continue;
  }
  const match = raw.match(/^---\r?\n([\s\S]*?)\r?\n---/);
  if (!match) {
    failures.push(`${where}: 프런트매터 블록이 없습니다`);
    continue;
  }
  const doc = parseDocument(match[1], { strict: true, uniqueKeys: true });
  if (doc.errors.length > 0) {
    failures.push(`${where}: ${doc.errors[0].message.split("\n")[0]}`);
    continue;
  }
  const data = doc.toJS();
  for (const key of ["name", "description"]) {
    if (typeof data?.[key] !== "string" || data[key].trim() === "") {
      failures.push(`${where}: \`${key}\` 필드가 없습니다`);
    }
  }
  if (typeof data?.name === "string") {
    const folder = basename(dirname(file));
    if (data.name !== folder) {
      failures.push(`${where}: name(\`${data.name}\`)이 폴더명(\`${folder}\`)과 다릅니다`);
    } else if (!NAME_PATTERN.test(data.name) || data.name.length > 64) {
      failures.push(`${where}: name은 소문자 영문·숫자·단일 하이픈, 최대 64자여야 합니다`);
    }
  }
}

if (failures.length > 0) {
  console.error(failures.join("\n"));
  console.error(
    `\nSKILL.md 프런트매터 오류 ${failures.length}건. 값에 ": "가 들어가거나 YAML 지시 문자로 시작하면 따옴표나 >- 블록으로 감싸세요.`,
  );
  process.exit(1);
}
console.log(`SKILL.md ${files.length}개의 프런트매터를 모두 정상적으로 읽었습니다.`);
