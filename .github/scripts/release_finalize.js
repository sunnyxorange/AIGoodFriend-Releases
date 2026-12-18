const { execFileSync } = require('node:child_process')
const { createHash } = require('node:crypto')
const { createReadStream, mkdirSync, readFileSync, rmSync, writeFileSync } = require('node:fs')
const { join } = require('node:path')

async function sha256File(filePath) {
  return new Promise((resolve, reject) => {
    const hash = createHash('sha256')
    const stream = createReadStream(filePath)
    stream.on('data', chunk => hash.update(chunk))
    stream.on('end', () => resolve(hash.digest('hex')))
    stream.on('error', reject)
  })
}

function fmtSize(bytes) {
  if (bytes >= 1024 * 1024) return `${(bytes / (1024 * 1024)).toFixed(2)} MiB`
  if (bytes >= 1024) return `${(bytes / 1024).toFixed(1)} KiB`
  return `${bytes} B`
}

function sortOrder(name) {
  if (name.includes('WebSetup')) return 1
  if (name.includes('Setup-x64')) return 2
  if (name.includes('Windows-x64')) return 3
  if (name.includes('macOS-arm64') && name.endsWith('.dmg')) return 4
  if (name.includes('macOS-arm64') && name.endsWith('.zip')) return 5
  if (name.includes('macOS-x64') && name.endsWith('.dmg')) return 6
  if (name.includes('macOS-x64') && name.endsWith('.zip')) return 7
  if (name.endsWith('.AppImage')) return 8
  if (name.endsWith('.deb')) return 9
  if (name.includes('Linux-x64') && name.endsWith('.tar.gz')) return 10
  if (name.includes('Linux-arm64') && name.endsWith('.tar.gz')) return 11
  if (name.includes('CLI-Portable')) return 12
  return 99
}

function boolEnv(name, defaultValue) {
  const raw = process.env[name]
  if (raw == null || String(raw).trim() === '') return defaultValue
  return String(raw).trim().toLowerCase() === 'true'
}

async function main() {
  const tag = String(process.env.TAG || '').trim()
  const ver = tag.replace(/^client-v/u, '')
  const repo = process.env.GITHUB_REPOSITORY
  const [owner, repoName] = repo.split('/')
  const portalUrl = `https://${owner}.github.io/${repoName}/`
  const mode = String(process.env.MODE || 'finalize').trim()
  const promoteLatest = boolEnv('PROMOTE_LATEST', false)
  const updatePortal = boolEnv('UPDATE_PORTAL', true)

  if (!tag) throw new Error('Missing TAG')
  if (!repo) throw new Error('Missing GITHUB_REPOSITORY')

  const binariesSha = execFileSync('git', ['rev-parse', 'origin/binaries-only'], { encoding: 'utf8' }).trim()

  const rel = JSON.parse(execFileSync('gh', ['api', `repos/${repo}/releases/tags/${tag}`], { encoding: 'utf8' }))
  const allAssets = (rel.assets || []).filter(a => !a.name.startsWith('agf-stage-payload-'))
  const presentSet = new Set(allAssets.map(a => a.name))

  if (mode === 'promote') {
    const missing = []
    if (!presentSet.has('latest.json')) missing.push('latest.json')
    const hasBundle = allAssets.some(a => /^agf-bundle-.*\.zip$/u.test(a.name))
    if (!hasBundle) missing.push('agf-bundle-*.zip')
    if (missing.length > 0) {
      throw new Error(`Release ${tag} is not fully assembled; missing required asset(s): ${missing.join(', ')}`)
    }
  } else {
    const expectedNames = [
      `AIGoodFriend-WebSetup-x64-v${ver}.exe`,
      `AIGoodFriend-Setup-x64-v${ver}.exe`,
      `AIGoodFriend-Windows-x64-v${ver}.zip`,
      `AIGoodFriend-macOS-arm64-v${ver}.dmg`,
      `AIGoodFriend-macOS-arm64-v${ver}.zip`,
      `AIGoodFriend-macOS-x64-v${ver}.dmg`,
      `AIGoodFriend-macOS-x64-v${ver}.zip`,
      `AIGoodFriend-Linux-x86_64-v${ver}.AppImage`,
      `AIGoodFriend-Linux-amd64-v${ver}.deb`,
      `AIGoodFriend-Linux-x64-v${ver}.tar.gz`,
      `AIGoodFriend-Linux-arm64-v${ver}.tar.gz`,
      `AIGoodFriend-CLI-Portable-v${ver}.zip`,
      `agf-bundle-${ver}.zip`,
      'latest.json',
    ]
    const missing = expectedNames.filter(n => !presentSet.has(n))
    if (missing.length > 0) {
      throw new Error(`Missing expected release assets (${missing.length}): ${missing.join(', ')}`)
    }
  }

  const verifyDir = '/tmp/agf-verify'
  rmSync(verifyDir, { recursive: true, force: true })
  mkdirSync(verifyDir, { recursive: true })

  const userAssets = allAssets
    .filter(a => a.name !== 'latest.json' && !a.name.startsWith('agf-bundle-'))
    .sort((a, b) => sortOrder(a.name) - sortOrder(b.name) || a.name.localeCompare(b.name))

  const manifestAssets = []
  for (const asset of userAssets) {
    let sha256 = String(asset.digest || '').replace(/^sha256:/u, '').toLowerCase()
    if (!/^[a-f0-9]{64}$/u.test(sha256)) {
      console.log(`Computing SHA-256 locally for ${asset.name}...`)
      execFileSync('gh', ['release', 'download', tag, '-p', asset.name, '-D', verifyDir, '--repo', repo, '--clobber'], { stdio: 'inherit' })
      sha256 = await sha256File(join(verifyDir, asset.name))
    }
    manifestAssets.push({
      name: asset.name,
      size: asset.size,
      sha256,
      url: `https://github.com/${repo}/releases/download/${tag}/${asset.name}`,
    })
  }
  rmSync(verifyDir, { recursive: true, force: true })

  // Force tag ref to binaries-only commit so Source code archives contain only NOTICE.txt
  let tagExists = false
  try {
    execFileSync('gh', ['api', `repos/${repo}/git/refs/tags/${tag}`], { stdio: 'ignore' })
    tagExists = true
  } catch {}
  if (tagExists) {
    execFileSync('gh', ['api', '--method', 'PATCH', `repos/${repo}/git/refs/tags/${tag}`, '-f', `sha=${binariesSha}`, '-F', 'force=true'], { stdio: 'inherit' })
  } else {
    execFileSync('gh', ['api', '--method', 'POST', `repos/${repo}/git/refs`, '-f', `ref=refs/tags/${tag}`, '-f', `sha=${binariesSha}`], { stdio: 'inherit' })
  }

  const notesLines = [
    `**纯净直连下载门户（推荐客户直接打开，无底部 \`Source code\` 干扰）**：${portalUrl}`,
    '',
    '> **下载提示**：请在下方 **Assets** 列表中选择对应操作系统的安装包下载（Windows 推荐 `< 80 KiB` 的 `WebSetup` 在线安装器或 `Setup` 离线完整包）。',
    `> **macOS 零弹窗一键安装（自动匹配 M1-M4 / Intel 并校验 SHA-256，不触发 Chrome 隔离标记）**：\`curl -fsSL ${portalUrl}install-mac.sh | bash\``,
    '> 若通过浏览器下载 `.dmg` 后出现“已损坏”或隔离提示：可右键打开镜像内的 `首次安装与打开` 脚本，或在终端执行 `xattr -cr /Applications/AIGoodFriend.app`。',
    '> 列表最底部的 `Source code (zip)` / `Source code (tar.gz)` 为 GitHub 平台强制自动生成的空说明包，内容已隔离为仅含 1 份 `NOTICE.txt` 声明文件，**不含任何程序或业务源码**。',
    '',
    '### 文件清单与 SHA-256 校验',
    '| 文件名 | 大小 | SHA-256 |',
    '| --- | --- | --- |',
    ...manifestAssets.map(a => `| [${a.name}](${a.url}) | ${fmtSize(a.size)} | \`${a.sha256}\` |`),
  ]
  const notesPath = '/tmp/agf-release-notes.md'
  writeFileSync(notesPath, notesLines.join('\n'), 'utf8')

  const editArgs = [
    'release',
    'edit',
    tag,
    '--repo',
    repo,
    '--target',
    'binaries-only',
    '--title',
    `AIGoodFriend Client ${tag}`,
    '--notes-file',
    notesPath,
  ]
  if (promoteLatest) {
    editArgs.push('--prerelease=false', '--latest')
  } else {
    editArgs.push('--prerelease=true')
  }
  execFileSync('gh', editArgs, { stdio: 'inherit' })

  if (!promoteLatest) {
    console.log('[finalize-release] promote_latest=false -> release stays pre-release; run promote-release.yml to roll out')
    return
  }

  if (!updatePortal) {
    console.log('[finalize-release] UPDATE_PORTAL=false -> skipping docs/releases-manifest.json & docs/index.html update so portal stays on current release.')
    return
  }

  mkdirSync('docs', { recursive: true })
  const manifest = {
    product: 'AIGoodFriend',
    tag,
    version: ver,
    publishedAt: new Date().toISOString(),
    releaseUrl: `https://github.com/${repo}/releases/tag/${tag}`,
    assets: manifestAssets,
  }
  writeFileSync('docs/releases-manifest.json', `${JSON.stringify(manifest, null, 2)}\n`, 'utf8')

  let indexHtml = readFileSync('docs/index.html', 'utf8')
  indexHtml = indexHtml.replace(/&lt;\s*75\s*KiB/gu, '&lt; 80 KiB')
  const fallbackBlock = [
    'const FALLBACK_MANIFEST = {',
    `      tag: '${tag}',`,
    `      version: '${ver}',`,
    '      assets: [',
    ...manifestAssets.map(a => `        { name: '${a.name}', size: ${a.size}, sha256: '${a.sha256}', url: '${a.url}' },`),
    '      ]',
    '    };',
  ].join('\n')
  indexHtml = indexHtml.replace(/const FALLBACK_MANIFEST = \{[\s\S]*?\r?\n    \};/u, fallbackBlock)
  writeFileSync('docs/index.html', indexHtml, 'utf8')
}

main().catch(err => {
  console.error(err)
  process.exit(1)
})
