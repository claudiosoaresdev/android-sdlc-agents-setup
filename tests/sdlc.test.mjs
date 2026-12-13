import assert from "node:assert/strict";
import { cpSync, existsSync, mkdirSync, mkdtempSync, readFileSync, writeFileSync, appendFileSync, chmodSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";

const SKILL = new URL("../skills/android-sdlc-agents-setup", import.meta.url).pathname;
const PLACEHOLDERS = ["AI_ENGINEER", "ARCHITECT", "CODE_REVIEWER", "DEVELOPER", "DOCS_WRITER", "ORCHESTRATOR", "PERFORMANCE_REVIEWER", "PLANNER", "RELEASE_ENGINEER", "SECURITY_REVIEWER", "TEST_WRITER", "UX_UI"];

const sh = (cmd, args, opts = {}) => spawnSync(cmd, args, { encoding: "utf8", ...opts });
const tmp = (p) => mkdtempSync(join(tmpdir(), p));

function androidRepo() {
  const dir = tmp("sdlc-repo-");
  sh("git", ["init", "-q", "-b", "main", dir]);
  writeFileSync(join(dir, "settings.gradle.kts"), 'include(":app")\n');
  writeFileSync(join(dir, "gradlew"), "#!/bin/sh\necho gradle \"$@\"\n");
  chmodSync(join(dir, "gradlew"), 0o755);
  return dir;
}

function blocks() {
  const dir = tmp("sdlc-blocks-");
  for (const p of PLACEHOLDERS) writeFileSync(join(dir, `SKILLS_${p}.md`), `- \`superpowers:verification-before-completion\` — always (${p})\n`);
  return dir;
}

const install = (skill, repo, b, ...extra) => sh("bash", [join(skill, "scripts/install.sh"), repo, "--skills", b, ...extra]);

test("test-hooks.sh: todos os casos passam nos hooks de referência", () => {
  const r = sh("bash", [join(SKILL, "scripts/test-hooks.sh"), join(SKILL, "references/hooks")]);
  assert.equal(r.status, 0, r.stdout + r.stderr);
  assert.match(r.stdout, /0 falha\(s\)/);
});

test("install: grava tudo, preenche placeholders e registra hooks por merge", () => {
  const repo = androidRepo();
  mkdirSync(join(repo, ".claude"));
  writeFileSync(join(repo, ".claude/settings.json"), JSON.stringify({ permissions: { allow: ["Bash(ls:*)"] }, hooks: { PreToolUse: [{ matcher: "Bash", hooks: [{ type: "command", command: "echo meu-hook" }] }] } }));
  const r = install(SKILL, repo, blocks());
  assert.equal(r.status, 0, r.stderr);
  assert.match(r.stdout, /novos: 26/);
  for (const f of [".claude/agents/developer.md", ".claude/commands/feature.md", ".claude/skills/claudiosoaresdev-android-sdlc-orchestrator/SKILL.md", ".claude/hooks/guard-git.sh", ".claude/scripts/verify.sh", ".claude/.android-sdlc-setup.json"]) {
    assert.ok(existsSync(join(repo, f)), `falta ${f}`);
  }
  const dev = readFileSync(join(repo, ".claude/agents/developer.md"), "utf8");
  assert.match(dev, /always \(DEVELOPER\)/);
  assert.doesNotMatch(dev, /\{\{/);
  const settings = JSON.parse(readFileSync(join(repo, ".claude/settings.json"), "utf8"));
  assert.deepEqual(settings.permissions, { allow: ["Bash(ls:*)"] });
  const pre = settings.hooks.PreToolUse.flatMap((e) => e.hooks.map((h) => h.command));
  assert.ok(pre.includes("echo meu-hook"));
  assert.ok(pre.some((c) => c.endsWith("guard-git.sh")) && pre.some((c) => c.endsWith("guard-release.sh")));
  assert.ok(settings.hooks.PostToolUse[0].hooks[0].command.endsWith("format.sh"));
});

test("install: rodar de novo não duplica hooks nem muda nada", () => {
  const repo = androidRepo();
  const b = blocks();
  install(SKILL, repo, b);
  const before = readFileSync(join(repo, ".claude/settings.json"), "utf8");
  const r = install(SKILL, repo, b);
  assert.equal(r.status, 0);
  assert.match(r.stdout, /novos: 0 · atualizados: 0 · iguais: 26/);
  assert.equal(readFileSync(join(repo, ".claude/settings.json"), "utf8"), before);
});

test("install: arquivo editado à mão bloqueia (exit 2) e --force sobrescreve", () => {
  const repo = androidRepo();
  const b = blocks();
  install(SKILL, repo, b);
  appendFileSync(join(repo, ".claude/agents/planner.md"), "\nminha regra\n");
  const r = install(SKILL, repo, b);
  assert.equal(r.status, 2);
  assert.match(r.stdout, /editados à mão: 1/);
  assert.match(readFileSync(join(repo, ".claude/agents/planner.md"), "utf8"), /minha regra/);
  assert.equal(install(SKILL, repo, b, "--force").status, 0);
  assert.doesNotMatch(readFileSync(join(repo, ".claude/agents/planner.md"), "utf8"), /minha regra/);
});

test("install: versão nova da skill atualiza arquivos não editados", () => {
  const repo = androidRepo();
  const b = blocks();
  install(SKILL, repo, b);
  const newer = join(tmp("sdlc-skill-"), "skill");
  cpSync(SKILL, newer, { recursive: true });
  appendFileSync(join(newer, "references/agents/architect.md"), "\nRegra nova da versão seguinte.\n");
  const r = install(newer, repo, b);
  assert.equal(r.status, 0, r.stderr);
  assert.match(r.stdout, /atualizados: 1/);
  assert.match(readFileSync(join(repo, ".claude/agents/architect.md"), "utf8"), /Regra nova/);
});

test("install: recusa bloco faltando, pasta sem Android e dry-run não grava", () => {
  const repo = androidRepo();
  const b = blocks();
  sh("rm", [join(b, "SKILLS_UX_UI.md")]);
  const missing = install(SKILL, repo, b);
  assert.equal(missing.status, 1);
  assert.match(missing.stderr, /SKILLS_UX_UI\.md/);

  const notAndroid = tmp("sdlc-plain-");
  sh("git", ["init", "-q", notAndroid]);
  assert.equal(install(SKILL, notAndroid, blocks()).status, 1);

  const dry = install(SKILL, repo, blocks(), "--dry-run");
  assert.equal(dry.status, 0);
  assert.ok(!existsSync(join(repo, ".claude/agents")), "dry-run não pode gravar");
});

test("verify.sh: monta as tarefas certas conforme o projeto", () => {
  const repo = androidRepo();
  const v = join(SKILL, "references/scripts/verify.sh");
  const run = (...a) => sh("bash", [v, ...a], { cwd: repo });
  assert.match(run("--dry-run").stdout, /testDebugUnitTest lintDebug assembleDebug --console=plain/);
  assert.match(run("--dry-run", "--variant=release", "--skip-lint").stdout, /testReleaseUnitTest assembleRelease --console/);
  writeFileSync(join(repo, "build.gradle.kts"), 'plugins { id("com.diffplug.spotless") }\n');
  assert.match(run("--dry-run").stdout, /spotlessCheck/);
  assert.equal(run("--nope").status, 64);
  const plain = tmp("sdlc-nogradle-");
  sh("git", ["init", "-q", plain]);
  assert.equal(sh("bash", [v, "--dry-run"], { cwd: plain }).status, 1);
});
