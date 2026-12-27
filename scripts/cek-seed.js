// Cek file seed SEBELUM dijalankan di database. Tanpa paket tambahan.
// Pakai: node scripts/cek-seed.mjs supabase/seeds/nama-file.sql
import { readFileSync } from 'node:fs'

const file = process.argv[2]
if (!file) {
  console.error('Pakai: node scripts/cek-seed.mjs <file.sql>')
  process.exit(1)
}
const sql = readFileSync(file, 'utf8').replace(/^\uFEFF/, '')

// Pecah SQL menjadi token; komentar dan spasi dibuang
const tokens = (sql.match(/--[^\n]*|\/\*[\s\S]*?\*\/|'(?:[^']|'')*'|\w+|\S/g) ?? [])
  .filter((t) => !t.startsWith('--') && !t.startsWith('/*'))
const is = (i, word) => tokens[i]?.toUpperCase() === word
const value = (t) => (t.startsWith("'") ? t.slice(1, -1).replaceAll("''", "'") : t)

// Ambil semua baris dari INSERT INTO public.<tabel> (kolom) VALUES (...), (...)
function rows(table) {
  const result = []
  for (let i = 0; i < tokens.length; i++) {
    if (!(is(i, 'INSERT') && is(i + 1, 'INTO'))) continue
    let j = i + 2
    if (is(j, 'PUBLIC') && tokens[j + 1] === '.') j += 2
    if (tokens[j]?.toLowerCase() !== table || tokens[j + 1] !== '(') continue
    const columns = []
    for (j += 2; j < tokens.length && tokens[j] !== ')'; j++) {
      if (tokens[j] !== ',') columns.push(tokens[j].toLowerCase())
    }
    if (!is(j + 1, 'VALUES')) continue
    j += 2
    while (tokens[j] === '(') {
      const values = []
      for (j += 1; j < tokens.length && tokens[j] !== ')'; j++) {
        if (tokens[j] !== ',') values.push(value(tokens[j]))
      }
      if (values.length !== columns.length) {
        console.error(`Format baris di tabel ${table} tidak dikenali (nilai harus teks atau angka langsung).`)
        process.exit(1)
      }
      result.push(Object.fromEntries(columns.map((c, k) => [c, values[k]])))
      j += 1
      if (tokens[j] !== ',') break
      j += 1
    }
  }
  return result
}

const questions = rows('questions')
const options = rows('options')
const keys = rows('answer_keys')
const problems = []

if (!questions.length || !options.length || !keys.length) {
  console.error('Soal, opsi, atau kunci tidak terbaca. File ini belum bisa dicek.')
  process.exit(1)
}

for (const [name, list, column] of [['soal', questions, 'id'], ['opsi', options, 'id'], ['kunci', keys, 'question_id']]) {
  const seen = new Set()
  for (const row of list) {
    if (seen.has(row[column])) problems.push(`ID ${name} dobel: ${row[column]}`)
    seen.add(row[column])
  }
}

const spread = { 1: 0, 2: 0, 3: 0, 4: 0 }
questions.forEach((q, index) => {
  const no = index + 1
  const own = options
    .filter((o) => o.question_id === q.id)
    .sort((a, b) => a.sort_order - b.sort_order)
  const key = keys.find((k) => k.question_id === q.id)
  const answer = own.find((o) => o.id === key?.correct_option_id)

  console.log(`\n${no}. ${q.question_text}`)
  for (const o of own) console.log(`   ${o === answer ? '>>' : '  '} ${o.option_text}`)
  console.log(`   Pembahasan: ${key?.explanation ?? '-'}`)

  if (own.length !== 4) problems.push(`Soal ${no}: jumlah opsi ${own.length}, harus 4`)
  if (new Set(own.map((o) => o.option_text.trim().toLowerCase())).size !== own.length) {
    problems.push(`Soal ${no}: ada teks opsi yang sama`)
  }
  if (new Set(own.map((o) => o.sort_order)).size !== own.length) {
    problems.push(`Soal ${no}: sort_order opsi dobel`)
  }
  if (!key) problems.push(`Soal ${no}: belum ada kunci`)
  else if (!answer) problems.push(`Soal ${no}: kunci bukan opsi milik soal ini`)
  else spread[answer.sort_order] = (spread[answer.sort_order] ?? 0) + 1
})

console.log(`\nJumlah soal: ${questions.length}`)
console.log('Sebaran posisi kunci:', Object.entries(spread).map(([p, n]) => `${p}=${n}`).join(', '))
if (questions.length < 20) console.log('Peringatan: kurang dari 20 soal.')

if (problems.length) {
  console.log('\nMASALAH STRUKTUR:')
  for (const p of problems) console.log(` - ${p}`)
  process.exitCode = 1
} else {
  console.log('\nStruktur OK. Benar tidaknya jawaban tetap harus kamu baca (tanda >>).')
}
