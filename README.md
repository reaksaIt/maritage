# គេហទំព័រគ្រប់គ្រងចំណងដៃ

គេហទំព័រមួយទំព័រ (HTML) ប្រើ Supabase សម្រាប់ចុះឈ្មោះ/ចូលគណនី និងរក្សាទុកទិន្នន័យ។ អ្នកប្រើម្នាក់ៗឃើញតែទិន្នន័យខ្លួនឯង។

## ឯកសារ
- `index.html` — គេហទំព័រ (ប្រើបានលើទូរស័ព្ទ និងកុំព្យូទ័រ)
- `config.js` — ដាក់ Supabase URL និង anon key
- `schema.sql` — បង្កើតតារាង និងច្បាប់សុវត្ថិភាព

## ជំហានរៀបចំ (ឥតគិតថ្លៃ)
1. ចុះឈ្មោះនៅ https://supabase.com › New project
2. SQL Editor › បិទភ្ជាប់ `schema.sql` › Run
3. Project Settings › API › ចម្លង Project URL និង anon public key ទៅដាក់ក្នុង `config.js`
4. Authentication › URL Configuration › ដាក់អាសយដ្ឋានគេហទំព័រ (ឧ. https://xxx.vercel.app) ជា Site URL
5. ដាក់ថតនេះលើ Vercel / Netlify (អូសទម្លាក់ថតក្នុង https://app.netlify.com/drop ក៏បាន)

## ទិន្នន័យទីតាំង
`places.json` (ខេត្ត › ស្រុក › ឃុំ › ភូមិ ជាភាសាខ្មែរ) ទាញចេញពីកញ្ចប់ npm [cambodia-gazetteer](https://www.npmjs.com/package/cambodia-gazetteer) (MIT) ដែលមានប្រភពពី NCDD gazetteer។
