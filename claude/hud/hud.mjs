#!/usr/bin/env node
// Claude Code status line.
// Receives a JSON payload on stdin and prints one or more lines to stdout.
// Runs on every status tick — keep it dependency-free and cheap.

import { execFileSync } from "node:child_process";
import { basename, relative } from "node:path";
import { readFileSync } from "node:fs";

const C = {
  reset: "\x1b[0m",
  dim: "\x1b[2m",
  bold: "\x1b[1m",
  red: "\x1b[31m",
  green: "\x1b[32m",
  yellow: "\x1b[33m",
  blue: "\x1b[34m",
  magenta: "\x1b[35m",
  cyan: "\x1b[36m",
};
const paint = (color, text) => `${color}${text}${C.reset}`;
const INTRA = " ";
const INTER = paint(C.dim, " │ ");
const joinGroup = (parts) => parts.filter(Boolean).join(INTRA);
const joinLine = (groups) => groups.filter(Boolean).join(INTER);

const readStdin = () => {
  try {
    return readFileSync(0, "utf8");
  } catch {
    return "";
  }
};

const parsePayload = (raw) => {
  if (!raw.trim()) return {};
  try {
    return JSON.parse(raw);
  } catch {
    return {};
  }
};

const tryGit = (args, cwd) => {
  try {
    return execFileSync("git", args, {
      cwd,
      encoding: "utf8",
      stdio: ["ignore", "pipe", "ignore"],
      timeout: 500,
    }).trim();
  } catch {
    return "";
  }
};

const thresholdColor = (pct) => {
  if (pct >= 80) return C.red;
  if (pct >= 60) return C.yellow;
  return C.green;
};

const progressBar = (pct, width = 10) => {
  const clamped = Math.max(0, Math.min(100, pct));
  const filled = Math.round((clamped / 100) * width);
  return "█".repeat(filled) + "░".repeat(width - filled);
};

const formatDuration = (ms) => {
  if (!Number.isFinite(ms) || ms <= 0) return "";
  const s = Math.floor(ms / 1000);
  const h = Math.floor(s / 3600);
  const m = Math.floor((s % 3600) / 60);
  if (h) return `${h}h${m}m`;
  if (m) return `${m}m${s % 60}s`;
  return `${s}s`;
};

const formatCountdown = (epochSeconds) => {
  if (!Number.isFinite(epochSeconds)) return "";
  const remaining = epochSeconds * 1000 - Date.now();
  if (remaining <= 0) return "now";
  return formatDuration(remaining);
};

const formatCost = (usd) => {
  if (!Number.isFinite(usd)) return "";
  if (usd < 0.01) return `${(usd * 100).toFixed(2)}¢`;
  if (usd < 1) return `${(usd * 100).toFixed(0)}¢`;
  return `$${usd.toFixed(2)}`;
};

const locationSegment = (cwd, projectDir) => {
  const project = paint(C.blue, basename(projectDir || cwd));
  if (!projectDir || cwd === projectDir) return project;
  const rel = relative(projectDir, cwd);
  return rel ? `${project}${paint(C.dim, "/" + rel)}` : project;
};

const gitSegment = (cwd, worktreeLabel) => {
  const branch =
    tryGit(["symbolic-ref", "--short", "HEAD"], cwd) ||
    tryGit(["rev-parse", "--short", "HEAD"], cwd);
  if (!branch) return "";

  const porcelain = tryGit(["status", "--porcelain"], cwd);
  const state = porcelain ? paint(C.yellow, "●") : paint(C.green, "✓");

  const ahead = tryGit(["rev-list", "--count", "@{u}..HEAD"], cwd);
  const behind = tryGit(["rev-list", "--count", "HEAD..@{u}"], cwd);
  const drift = [
    ahead && ahead !== "0" ? paint(C.green, `↑${ahead}`) : "",
    behind && behind !== "0" ? paint(C.red, `↓${behind}`) : "",
  ].join("");

  const wt = worktreeLabel ? paint(C.dim, ` ⎇${worktreeLabel}`) : "";
  return `${paint(C.magenta, " " + branch)}${drift} ${state}${wt}`;
};

const modelSegment = (model) => {
  const name = model?.display_name || model?.id || "claude";
  return paint(C.bold + C.cyan, name.slice(-40));
};

const effortSegment = (effort) => (effort?.level ? paint(C.dim, `(${effort.level})`) : "");

const styleSegment = (style) => {
  const name = style?.name;
  return name && name !== "default" ? paint(C.dim, `[${name}]`) : "";
};

const sessionSegment = (p) => {
  if (p.session_name) return paint(C.bold, p.session_name);
  if (p.session_id) return paint(C.dim, p.session_id.slice(0, 6));
  return "";
};

const agentSegment = (agent) =>
  agent?.name ? paint(C.magenta, `@${agent.name}`) : "";

const vimSegment = (vim) => {
  if (!vim?.mode) return "";
  const color = vim.mode === "INSERT" ? C.green : C.yellow;
  return paint(color, vim.mode);
};

const contextSegment = (cw, exceeds200k) => {
  if (!cw) return "";
  const pct = cw.used_percentage;
  if (!Number.isFinite(pct)) return "";
  const color = thresholdColor(pct);
  const warn = exceeds200k ? paint(C.red, " ⚠") : "";
  return `${paint(C.dim, "ctx")} ${paint(color, progressBar(pct))} ${paint(
    color,
    `${Math.floor(pct)}%`,
  )}${warn}`;
};

const costSegment = (cost) => {
  if (!cost) return "";
  const out = [];
  const money = formatCost(cost.total_cost_usd);
  if (money) out.push(paint(C.green, money));
  const lines = [];
  if (cost.total_lines_added) lines.push(paint(C.green, `+${cost.total_lines_added}`));
  if (cost.total_lines_removed) lines.push(paint(C.red, `-${cost.total_lines_removed}`));
  if (lines.length) out.push(lines.join("/"));
  const dur = formatDuration(cost.total_duration_ms);
  if (dur) out.push(paint(C.dim, dur));
  return out.join(" ");
};

const rateLimitSegment = (rl) => {
  if (!rl) return "";
  const render = (label, window) => {
    if (!window || !Number.isFinite(window.used_percentage)) return "";
    const pct = window.used_percentage;
    const color = thresholdColor(pct);
    const reset = formatCountdown(window.resets_at);
    const tail = reset ? paint(C.dim, `→${reset}`) : "";
    return `${paint(C.dim, label)} ${paint(color, `${Math.round(pct)}%`)}${tail}`;
  };
  return [render("5h", rl.five_hour), render("7d", rl.seven_day)]
    .filter(Boolean)
    .join(" ");
};

const main = () => {
  const p = parsePayload(readStdin());
  const cwd = p.cwd || p.workspace?.current_dir || process.cwd();
  const projectDir = p.workspace?.project_dir || cwd;
  const worktreeLabel =
    p.worktree?.name || p.workspace?.git_worktree || "";

  const runtime = joinGroup([
    modelSegment(p.model),
    effortSegment(p.effort),
    styleSegment(p.output_style),
    agentSegment(p.agent),
    vimSegment(p.vim),
  ]);
  const session = sessionSegment(p);
  const workspace = joinGroup([
    locationSegment(cwd, projectDir),
    gitSegment(cwd, worktreeLabel),
  ]);

  const line1 = joinLine([runtime, session, workspace]);
  const line2 = joinLine([
    contextSegment(p.context_window, p.exceeds_200k_tokens),
    costSegment(p.cost),
    rateLimitSegment(p.rate_limits),
  ]);

  process.stdout.write(line2 ? `${line1}\n${line2}` : line1);
};

main();
