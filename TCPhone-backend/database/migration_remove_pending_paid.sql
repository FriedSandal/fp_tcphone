-- Pilih schema target terlebih dahulu:
-- Railway : USE railway;
-- Lokal   : USE tcphone;

-- Migrasi data lama agar tidak ada status pending / paid yang tersisa
UPDATE transactions
SET status = 'Diproses'
WHERE status IN ('pending', 'paid');

-- Hapus nilai ENUM pending dan paid serta ubah default menjadi Diproses
ALTER TABLE transactions
    MODIFY COLUMN status ENUM('Diproses', 'Dikirim', 'Selesai', 'Dibatalkan')
    NOT NULL DEFAULT 'Diproses';
