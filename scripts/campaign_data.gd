extends RefCounted
class_name DarkWhisperCampaign

# Unified story reference used by the Full Edition project.
# Chapter progression is designed as a single continuous campaign.
const CHAPTERS := [
    {"id": 1, "title": "THE ABANDONED WARD", "location": "Rumah Sakit Saint Dymphna", "objective": "Temukan kunci dan kartu akses, lalu keluar dari Ward B3.", "threat": "The Patient", "summary": "Pasien 17 terbangun tanpa ingatan. Catatan yang ditemukan mengungkap eksperimen Dr. Voss."},
    {"id": 2, "title": "BELOW THE SILENCE", "location": "Laboratorium bawah tanah", "objective": "Pulihkan daya lift, kumpulkan tiga rekaman eksperimen, dan hindari The Surgeon.", "threat": "The Surgeon", "summary": "Di bawah rumah sakit, rekaman eksperimen menunjukkan bahwa Pasien 17 bukan satu-satunya subjek."},
    {"id": 3, "title": "THE HOLLOW HOME", "location": "Rumah keluarga Voss", "objective": "Susun foto keluarga, pecahkan puzzle ruang kerja, dan temukan identitas Pasien 17.", "threat": "The Watcher", "summary": "Petunjuk membawa pemain ke rumah keluarga Voss. Ingatan yang hilang mulai kembali, tetapi setiap jawaban memunculkan kebohongan baru."},
    {"id": 4, "title": "LAST BREATH", "location": "Sayap isolasi dan ruang inti", "objective": "Tentukan nasib eksperimen dan hadapi konsekuensi pilihan sebelumnya.", "threat": "The Whisper", "summary": "Semua bukti bertemu di ruang inti. Pilihan pemain menentukan siapa yang akan keluar dan kebenaran mana yang tersisa."}
]

const ENDINGS := {
    "mercy": "ENDING: MERCY — eksperimen dihentikan dan para subjek dibebaskan.",
    "truth": "ENDING: THE TRUTH — seluruh bukti dipublikasikan, tetapi Pasien 17 menghilang.",
    "silence": "ENDING: SILENCE — rahasia tetap terkubur dan siklus dimulai kembali."
}

const EVIDENCE := {
    "patient_note": {"title": "Catatan Pasien 17", "chapter": 1, "text": "Prosedur penghapusan ingatan gagal. Jangan ikuti suara dari ruang bawah tanah."},
    "voss_tape": {"title": "Rekaman Dr. Voss", "chapter": 2, "text": "Subjek menunjukkan respons terhadap frekuensi suara yang tidak tercatat dalam protokol."},
    "family_photo": {"title": "Foto Keluarga Voss", "chapter": 3, "text": "Satu wajah pada foto telah dicoret, tetapi bayangannya masih terlihat."},
    "core_log": {"title": "Log Ruang Inti", "chapter": 4, "text": "Prosedur dapat dihentikan hanya dari panel kontrol pusat."}
}
