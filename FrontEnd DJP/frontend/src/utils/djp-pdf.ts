import jsPDF from 'jspdf'
import html2canvas from 'html2canvas'
import * as JSZipModule from 'jszip'
import smfLogo from '@images/logo-smf-orig.svg'

const JSZip = (JSZipModule as any).default || JSZipModule

export interface JobTitleListItem {
  id: number
  job_title: string
  divisi: string
  jenjang: string
  code: string
  status_verifikasi: string
  tgl_approved: string
  year?: number
  version?: number
  is_firm?: boolean
  parent_djp_id?: number
  status?: string
}

export interface TJUItem {
  no: number
  id_tju: string
  tanggung_jawab_utama: string
  output: string
  kpi: string
  tingkat_kepentingan: string
  kewenangan: string
}

export interface AktivitasItem {
  no: number
  id: number
  tanggung_jawab_utama: string
  aktivitas: string
}

export interface LingkunganItem {
  no: number
  id_lingkungan: number
  lingkungan_kerja: string
  skala: number
}

export interface HubunganKerjaItem {
  no: number
  pihak: string
  is_informatif: boolean
  is_konsultatif: boolean
  is_koordinatif: boolean
  deskripsi: string
}

export interface PendidikanItem {
  no: number
  tingkat_pendidikan: string
  jurusan: string
}

export interface PengalamanItem {
  no: number
  lama_pengalaman: string
  bidang: string
}

export interface KompetensiItem {
  no?: number
  id?: number
  kode: string
  nama: string
  kategori: string
  standar_level: number
}

export interface DJPDetail {
  id: number
  job_title: string
  kode_dokumen: string
  direktorat: string
  divisi: string
  jenjang: string
  atasan_langsung: string
  bawahan_langsung: string[]
  created_reviewed_date: string
  created_reviewed_by: string
  last_updated_date: string
  last_updated_by: string
  approved_date: string
  approved_by: string
  status_verifikasi: string
  misi_jabatan: string
  penjelasan: string
  tju_list: TJUItem[]
  aktivitas_list: AktivitasItem[]
  lingkungan_kerja: LingkunganItem[]
  hubungan_internal: HubunganKerjaItem[]
  hubungan_eksternal: HubunganKerjaItem[]
  pendidikan_list: PendidikanItem[]
  sertifikat_list: string[]
  pengalaman_list: PengalamanItem[]
  kompetensi: string
  kompetensi_list?: KompetensiItem[]
  year?: number
  version?: number
  is_firm?: boolean
  parent_djp_id?: number
  catatan_penyesuaian?: string
}

// Clean filename for safety across operating systems
export function sanitizeJobTitleFilename(jobTitle: string): string {
  if (!jobTitle) return 'Dokumen_DJP'
  const sanitized = jobTitle
    .replace(/[/\\?%*:|"<>]/g, '-')
    .replace(/\s+/g, ' ')
    .trim()
  return sanitized || 'Dokumen_DJP'
}

// Base64 PNG logo SMF extracted for reliable, instant canvas rendering
export const SMF_LOGO_BASE64 = 'data:image/png;base64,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'

function getLevelBadgeStyleString(lvl: number): string {
  switch (lvl) {
    case 5:
      return 'background-color: #002b49; color: #ffffff; border: 1px solid #002b49;'
    case 4:
      return 'background-color: #e0f2fe; color: #0369a1; border: 1px solid #7dd3fc;'
    case 3:
      return 'background-color: #f0fdf4; color: #15803d; border: 1px solid #86efac;'
    case 2:
      return 'background-color: #fefce8; color: #a16207; border: 1px solid #fde047;'
    default:
      return 'background-color: #f8fafc; color: #475569; border: 1px solid #cbd5e1;'
  }
}

// Generate self-contained HTML for a single DJP document
export function renderDJPPdfHtml(djp: DJPDetail): string {
  const tjuRows = (djp.tju_list && djp.tju_list.length > 0)
    ? djp.tju_list.map(tju => `
        <tr>
          <td style="text-align: center; font-weight: 500;">${tju.no}</td>
          <td style="font-weight: 600;">${tju.tanggung_jawab_utama || '-'}</td>
          <td>${tju.output || '-'}</td>
          <td>${tju.kpi || '-'}</td>
          <td style="text-align: center;">${tju.tingkat_kepentingan || '-'}</td>
          <td>${tju.kewenangan || '-'}</td>
        </tr>
      `).join('')
    : `<tr><td colspan="6" style="text-align: center; padding: 12px; color: #64748b; font-style: italic;">Belum ada data Tanggung Jawab Utama yang dicatat.</td></tr>`

  // Group activities
  const groupedAktivitas: { tju: string; items: AktivitasItem[] }[] = []
  if (djp.aktivitas_list && djp.aktivitas_list.length > 0) {
    const map = new Map<string, AktivitasItem[]>()
    djp.aktivitas_list.forEach(akt => {
      const key = akt.tanggung_jawab_utama || 'Aktivitas Umum'
      if (!map.has(key)) {
        map.set(key, [])
        groupedAktivitas.push({ tju: key, items: map.get(key)! })
      }
      map.get(key)!.push(akt)
    })
  }

  let aktivitasCounter = 1
  const aktivitasRows = (groupedAktivitas.length > 0)
    ? groupedAktivitas.map(group => `
        <tr style="background-color: #f1f5f9;">
          <td colspan="2" style="font-weight: 700; color: #002b49; padding: 6px 8px;">
            ${group.tju}
          </td>
        </tr>
        ${group.items.map(akt => `
          <tr>
            <td style="text-align: center; width: 45px; font-weight: 500;">${aktivitasCounter++}</td>
            <td>${akt.aktivitas || '-'}</td>
          </tr>
        `).join('')}
      `).join('')
    : `<tr><td colspan="2" style="text-align: center; padding: 12px; color: #64748b; font-style: italic;">Belum ada rincian aktivitas yang dicatat.</td></tr>`

  const lingkunganRows = (djp.lingkungan_kerja && djp.lingkungan_kerja.length > 0)
    ? djp.lingkungan_kerja.map(env => `
        <tr>
          <td style="text-align: center;">${env.no}</td>
          <td style="text-align: start;">${env.lingkungan_kerja}</td>
          <td style="text-align: center; font-weight: bold; font-size: 13px;">${env.skala === 1 ? '✓' : ''}</td>
          <td style="text-align: center; font-weight: bold; font-size: 13px;">${env.skala === 2 ? '✓' : ''}</td>
          <td style="text-align: center; font-weight: bold; font-size: 13px;">${env.skala === 3 ? '✓' : ''}</td>
          <td style="text-align: center; font-weight: bold; font-size: 13px;">${env.skala === 4 ? '✓' : ''}</td>
        </tr>
      `).join('')
    : `<tr><td colspan="6" style="text-align: center; padding: 10px; color: #64748b; font-style: italic;">Standar lingkungan perkantoran internal (Normal Indoor).</td></tr>`

  const hubunganInternalRows = (djp.hubungan_internal && djp.hubungan_internal.length > 0)
    ? djp.hubungan_internal.map(hub => `
        <tr>
          <td style="text-align: center; font-weight: 500;">${hub.no}</td>
          <td style="font-weight: 600;">${hub.pihak}</td>
          <td style="text-align: center; font-weight: bold;">${hub.is_informatif ? 'X' : ''}</td>
          <td style="text-align: center; font-weight: bold;">${hub.is_konsultatif ? 'X' : ''}</td>
          <td style="text-align: center; font-weight: bold;">${hub.is_koordinatif ? 'X' : ''}</td>
          <td>${hub.deskripsi || '-'}</td>
        </tr>
      `).join('')
    : `<tr><td colspan="6" style="text-align: center; padding: 8px; color: #64748b;">-</td></tr>`

  const hubunganEksternalRows = (djp.hubungan_eksternal && djp.hubungan_eksternal.length > 0)
    ? djp.hubungan_eksternal.map(hub => `
        <tr>
          <td style="text-align: center; font-weight: 500;">${hub.no}</td>
          <td style="font-weight: 600;">${hub.pihak}</td>
          <td style="text-align: center; font-weight: bold;">${hub.is_informatif ? 'X' : ''}</td>
          <td style="text-align: center; font-weight: bold;">${hub.is_konsultatif ? 'X' : ''}</td>
          <td style="text-align: center; font-weight: bold;">${hub.is_koordinatif ? 'X' : ''}</td>
          <td>${hub.deskripsi || '-'}</td>
        </tr>
      `).join('')
    : `<tr><td colspan="6" style="text-align: center; padding: 8px; color: #64748b;">-</td></tr>`

  const pendidikanRows = (djp.pendidikan_list && djp.pendidikan_list.length > 0)
    ? djp.pendidikan_list.map(pend => `
        <tr>
          <td style="text-align: center;">${pend.no}</td>
          <td>${pend.jurusan || '-- Semua Jurusan Terkait --'}</td>
          <td style="text-align: center; font-weight: 600;">${pend.tingkat_pendidikan}</td>
        </tr>
      `).join('')
    : `<tr><td colspan="3" style="text-align: center; padding: 8px; color: #64748b; font-style: italic;">Minimal Sarjana (S1) pada bidang yang relevan.</td></tr>`

  const sertifikatRows = (djp.sertifikat_list && djp.sertifikat_list.length > 0)
    ? djp.sertifikat_list.map((sert, idx) => `
        <tr>
          <td style="text-align: center;">${idx + 1}</td>
          <td style="font-weight: 500;">${sert}</td>
        </tr>
      `).join('')
    : `<tr><td colspan="2" style="text-align: center; padding: 8px; color: #64748b;">-</td></tr>`

  const pengalamanRows = (djp.pengalaman_list && djp.pengalaman_list.length > 0)
    ? djp.pengalaman_list.map(exp => `
        <tr>
          <td style="text-align: center;">${exp.no}</td>
          <td><strong>${exp.lama_pengalaman}</strong>${exp.bidang ? ` - ${exp.bidang}` : ''}</td>
        </tr>
      `).join('')
    : `<tr><td colspan="2" style="text-align: center; padding: 8px; color: #64748b; font-style: italic;">Sesuai kualifikasi dan pengalaman operasional SMF.</td></tr>`

  const kompetensiRows = (djp.kompetensi_list && djp.kompetensi_list.length > 0)
    ? djp.kompetensi_list.map((comp, idx) => `
        <tr>
          <td style="text-align: center; font-weight: 500;">${idx + 1}</td>
          <td style="text-align: center; font-family: monospace; font-weight: bold; color: #005690;">${comp.kode}</td>
          <td style="font-weight: 500;">${comp.nama}</td>
          <td style="color: #64748b; font-size: 8pt;">${comp.kategori}</td>
          <td style="text-align: center;">
            <span style="display: inline-block; font-weight: bold; padding: 1px 6px; border-radius: 4px; font-size: 8pt; ${getLevelBadgeStyleString(comp.standar_level)}">
              Level ${comp.standar_level}
            </span>
          </td>
        </tr>
      `).join('')
    : ''

  const bawahanHtml = (djp.bawahan_langsung && djp.bawahan_langsung.length > 0)
    ? djp.bawahan_langsung.map(b => `<div style="font-size: 9pt; margin-bottom: 2px;">${b}</div>`).join('')
    : `<div style="font-size: 8.5pt; color: #64748b; font-style: italic;">- Tidak ada bawahan langsung -</div>`

  const css = `
    * { box-sizing: border-box; }
    .djp-page {
      width: 794px;
      min-height: 1123px;
      padding: 30px 35px;
      background: #ffffff;
      color: #1a202c;
      font-family: 'Public Sans', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
      font-size: 9pt;
      line-height: 1.4;
      position: relative;
    }
    .djp-approval-table {
      border-collapse: collapse;
      font-size: 8.5pt;
      width: 320px;
      text-align: center;
    }
    .djp-approval-table th, .djp-approval-table td {
      border: 1px solid #718096;
      padding: 3px 5px;
    }
    .djp-approval-table th {
      background-color: #f1f5f9;
      color: #334155;
      font-weight: 700;
    }
    .djp-main-banner {
      background-color: #005690;
      color: #ffffff;
      font-size: 13pt;
      font-weight: 800;
      text-align: center;
      padding: 6px;
      letter-spacing: 0.8px;
    }
    .djp-sub-banner {
      background-color: #4ba3e3;
      color: #ffffff;
      font-size: 9.5pt;
      font-weight: 600;
      text-align: center;
      padding: 3px;
    }
    .djp-title-banner {
      background-color: #002b49;
      color: #ffffff;
      font-size: 14pt;
      font-weight: 800;
      text-align: center;
      padding: 6px;
      letter-spacing: 0.5px;
      margin-bottom: 12px;
    }
    .djp-section-header {
      background-color: #005690;
      color: #ffffff;
      font-size: 9.5pt;
      font-weight: 700;
      letter-spacing: 0.3px;
      padding: 4px 8px;
      margin-top: 10px;
      margin-bottom: 2px;
    }
    .djp-section-desc {
      background-color: #f8fafc;
      border-left: 3px solid #005690;
      color: #4a5568;
      font-size: 8pt;
      font-style: italic;
      margin-bottom: 6px;
      padding: 3px 8px;
    }
    .djp-content-box {
      border: 1px solid #cbd5e1;
      background-color: #ffffff;
      font-size: 9pt;
      line-height: 1.5;
      padding: 6px 10px;
      margin-bottom: 8px;
    }
    .djp-table {
      border-collapse: collapse;
      font-size: 8.5pt;
      width: 100%;
      margin-bottom: 10px;
    }
    .djp-table th, .djp-table td {
      border: 1px solid #718096;
      padding: 3px 6px;
      vertical-align: middle;
    }
    .djp-th-row th {
      background-color: #e2e8f0;
      color: #1a202c;
      font-size: 8pt;
      font-weight: 700;
    }
  `

  return `
    <style>${css}</style>

    <!-- PAGE 1: KOP SURAT, PROFILE, ATASAN/BAWAHAN, MISI, ILUSTRASI, TJU -->
    <div class="djp-page" id="djp-pdf-page-1">
      <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 12px;">
        <div>
          <img src="${smfLogo}" alt="SMF Logo" style="height: 52px; width: auto;" />
        </div>
        <div>
          <table class="djp-approval-table">
            <thead>
              <tr>
                <th>Created & Reviewed by</th>
                <th>Last Updated by</th>
                <th>Approved by</th>
              </tr>
            </thead>
            <tbody>
              <tr>
                <td>${djp.created_reviewed_date || '-'}</td>
                <td>${djp.last_updated_date || '-'}</td>
                <td>${djp.approved_date || '-'}</td>
              </tr>
              <tr>
                <td style="font-weight: 600;">${djp.created_reviewed_by || '-'}</td>
                <td style="font-weight: 600;">${djp.last_updated_by || '-'}</td>
                <td style="font-weight: 600;">${djp.approved_by || '-'}</td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>

      <div class="djp-main-banner">DISTINCT JOB PROFILE</div>
      <div class="djp-sub-banner">${djp.kode_dokumen || ''} &nbsp;|&nbsp; ${djp.direktorat || ''} &nbsp;|&nbsp; ${djp.divisi || ''}</div>
      <div class="djp-title-banner">${djp.job_title || ''}</div>

      <table class="djp-table" style="margin-bottom: 10px;">
        <tr>
          <td style="width: 50%; vertical-align: top;">
            <div style="font-weight: 700; font-size: 8pt; text-transform: uppercase; color: #002b49; margin-bottom: 3px;">Atasan Langsung</div>
            <div style="font-weight: 600; font-size: 9pt;">${djp.atasan_langsung || '-'}</div>
          </td>
          <td style="width: 50%; vertical-align: top;">
            <div style="font-weight: 700; font-size: 8pt; text-transform: uppercase; color: #002b49; margin-bottom: 3px;">Bawahan Langsung</div>
            ${bawahanHtml}
          </td>
        </tr>
      </table>

      <div class="djp-section-header">MISI ATAU TUJUAN JABATAN <span style="font-style: italic; font-weight: normal; text-transform: lowercase;">Job Mission</span></div>
      <div class="djp-section-desc">Pernyataan singkat mengenai alasan keberadaan job title ini di dalam organisasi</div>
      <div class="djp-content-box">${djp.misi_jabatan || '-'}</div>

      <div class="djp-section-header">PENJELASAN PEKERJAAN <span style="font-style: italic; font-weight: normal; text-transform: lowercase;">Job Illustration</span></div>
      <div class="djp-section-desc">Gambaran atau ilustrasi pekerjaan secara umum yang dilakukan oleh pemangku jabatan</div>
      <div class="djp-content-box">${djp.penjelasan || '-'}</div>

      <div class="djp-section-header">TANGGUNG JAWAB UTAMA <span style="font-style: italic; font-weight: normal; text-transform: lowercase;">Main Responsibility</span></div>
      <div class="djp-section-desc">Tanggung jawab utama yang memberikan kontribusi terhadap pencapaian misi jabatan, keluaran/output, kpi, dan kewenangan.</div>
      <table class="djp-table">
        <thead>
          <tr class="djp-th-row">
            <th style="width: 32px; text-align: center;">No</th>
            <th style="width: 27%;">Tanggung Jawab Utama</th>
            <th style="width: 24%;">Output</th>
            <th style="width: 24%;">KPI</th>
            <th style="width: 8%; text-align: center;">Kepentingan</th>
            <th style="width: 17%;">Kewenangan</th>
          </tr>
        </thead>
        <tbody>
          ${tjuRows}
        </tbody>
      </table>
    </div>

    <!-- PAGE 2: AKTIVITAS -->
    <div class="djp-page" id="djp-pdf-page-2">
      <div class="djp-section-header" style="margin-top: 0;">AKTIVITAS <span style="font-style: italic; font-weight: normal; text-transform: lowercase;">Activities</span></div>
      <div class="djp-section-desc">Daftar kegiatan atau aktivitas yang dilakukan oleh pemangku jabatan yang terkait dengan tanggung jawab utama.</div>
      <table class="djp-table">
        <thead>
          <tr class="djp-th-row">
            <th style="width: 35%;">Tanggung Jawab Utama & Tanggung Jawab Lainnya</th>
            <th>Aktivitas</th>
          </tr>
        </thead>
        <tbody>
          ${aktivitasRows}
        </tbody>
      </table>
    </div>

    <!-- PAGE 3: LINGKUNGAN KERJA, HUBUNGAN KERJA, PERSYARATAN & KOMPETENSI -->
    <div class="djp-page" id="djp-pdf-page-3">
      <div class="djp-section-header" style="margin-top: 0;">KONDISI LINGKUNGAN KERJA <span style="font-style: italic; font-weight: normal; text-transform: lowercase;">Working Environment</span></div>
      <div class="djp-section-desc">Kondisi lingkungan kerja yang dihadapi oleh pemangku jabatan</div>
      <table class="djp-table" style="text-align: center;">
        <thead>
          <tr class="djp-th-row">
            <th style="width: 35px;">No</th>
            <th style="text-align: start;">Kondisi Lingkungan Kerja</th>
            <th style="width: 90px;">Tidak Pernah</th>
            <th style="width: 90px;">Jarang</th>
            <th style="width: 90px;">Sering</th>
            <th style="width: 90px;">Selalu</th>
          </tr>
        </thead>
        <tbody>
          ${lingkunganRows}
        </tbody>
      </table>

      <div class="djp-section-header">HUBUNGAN KERJA <span style="font-style: italic; font-weight: normal; text-transform: lowercase;">Working Relationship</span></div>
      <div class="djp-section-desc">Hubungan kerja internal perusahaan maupun dengan pihak eksternal.</div>

      <div style="font-weight: 700; font-size: 8pt; text-transform: uppercase; color: #002b49; margin-bottom: 2px;">INTERNAL</div>
      <table class="djp-table">
        <thead>
          <tr class="djp-th-row">
            <th style="width: 30px; text-align: center;">No</th>
            <th style="width: 28%;">Pihak</th>
            <th style="width: 75px; text-align: center;">Informatif</th>
            <th style="width: 75px; text-align: center;">Konsultatif</th>
            <th style="width: 75px; text-align: center;">Koordinatif</th>
            <th>Deskripsi Hubungan</th>
          </tr>
        </thead>
        <tbody>
          ${hubunganInternalRows}
        </tbody>
      </table>

      <div style="font-weight: 700; font-size: 8pt; text-transform: uppercase; color: #002b49; margin-bottom: 2px;">EKSTERNAL</div>
      <table class="djp-table">
        <thead>
          <tr class="djp-th-row">
            <th style="width: 30px; text-align: center;">No</th>
            <th style="width: 28%;">Pihak</th>
            <th style="width: 75px; text-align: center;">Informatif</th>
            <th style="width: 75px; text-align: center;">Konsultatif</th>
            <th style="width: 75px; text-align: center;">Koordinatif</th>
            <th>Deskripsi Hubungan</th>
          </tr>
        </thead>
        <tbody>
          ${hubunganEksternalRows}
        </tbody>
      </table>

      <div class="djp-section-header">PERSYARATAN <span style="font-style: italic; font-weight: normal; text-transform: lowercase;">Requirement</span></div>
      <div class="djp-section-desc">Persyaratan pendidikan dan pengalaman untuk mengisi posisi jabatan ini</div>

      <div style="font-weight: 700; font-size: 8pt; text-transform: uppercase; color: #002b49; margin-bottom: 2px;">PENDIDIKAN</div>
      <table class="djp-table">
        <thead>
          <tr class="djp-th-row">
            <th style="width: 30px; text-align: center;">No</th>
            <th>Jurusan / Bidang Pendidikan</th>
            <th style="width: 140px; text-align: center;">Tingkat</th>
          </tr>
        </thead>
        <tbody>
          ${pendidikanRows}
        </tbody>
      </table>

      <div style="display: flex; gap: 12px; margin-bottom: 10px;">
        <div style="flex: 1;">
          <div style="font-weight: 700; font-size: 8pt; text-transform: uppercase; color: #002b49; margin-bottom: 2px;">SERTIFIKASI</div>
          <table class="djp-table">
            <thead>
              <tr class="djp-th-row">
                <th style="width: 30px; text-align: center;">No</th>
                <th>Nama Sertifikasi</th>
              </tr>
            </thead>
            <tbody>
              ${sertifikatRows}
            </tbody>
          </table>
        </div>
        <div style="flex: 1;">
          <div style="font-weight: 700; font-size: 8pt; text-transform: uppercase; color: #002b49; margin-bottom: 2px;">PENGALAMAN KERJA</div>
          <table class="djp-table">
            <thead>
              <tr class="djp-th-row">
                <th style="width: 30px; text-align: center;">No</th>
                <th>Lama Pengalaman & Bidang</th>
              </tr>
            </thead>
            <tbody>
              ${pengalamanRows}
            </tbody>
          </table>
        </div>
      </div>
    </div>

    <!-- PAGE 4: KOMPETENSI -->
    <div class="djp-page" id="djp-pdf-page-4">
      <div class="djp-section-header">KOMPETENSI <span style="font-style: italic; font-weight: normal; text-transform: lowercase;">Competency</span></div>
      <div class="djp-section-desc">Standar kompetensi dan tingkat kecakapan (level) yang dipersyaratkan</div>
      ${kompetensiRows ? `
        <table class="djp-table">
          <thead>
            <tr class="djp-th-row">
              <th style="width: 30px; text-align: center;">No</th>
              <th style="width: 85px; text-align: center;">Kode</th>
              <th>Nama Kompetensi</th>
              <th style="width: 130px;">Kategori</th>
              <th style="width: 100px; text-align: center;">Standar Level</th>
            </tr>
          </thead>
          <tbody>
            ${kompetensiRows}
          </tbody>
        </table>
      ` : `
        <div class="djp-content-box">${djp.kompetensi || 'Kompetensi yang dibutuhkan untuk jabatan ini dapat dilihat pada Kamus Kompetensi dan Matriks Kompetensi SMF'}</div>
      `}
    </div>
  `
}

// Build a jsPDF document from DJPDetail
export async function buildDJPPdf(djp: DJPDetail): Promise<jsPDF> {
  const container = document.createElement('div')
  container.style.position = 'fixed'
  container.style.left = '-9999px'
  container.style.top = '0'
  container.style.width = '794px'
  container.style.backgroundColor = '#ffffff'
  container.style.zIndex = '-9999'
  container.innerHTML = renderDJPPdfHtml(djp)
  document.body.appendChild(container)

  try {
    // Wait for DOM to finish settling and all images to load/decode
    await new Promise(resolve => setTimeout(resolve, 80))
    const images = Array.from(container.querySelectorAll('img'))
    await Promise.all(
      images.map(img =>
        img.complete
          ? img.decode().catch(() => {})
          : new Promise<void>(resolve => {
              img.onload = () => img.decode().catch(() => {}).finally(resolve)
              img.onerror = () => resolve()
            }),
      ),
    )

    const pdf = new jsPDF({
      orientation: 'p',
      unit: 'mm',
      format: 'a4',
      compress: true,
    })

    const pdfWidth = 210
    const pdfHeight = 297
    const renderScale = 2

    const pageElements = [
      container.querySelector('#djp-pdf-page-1') as HTMLElement,
      container.querySelector('#djp-pdf-page-2') as HTMLElement,
      container.querySelector('#djp-pdf-page-3') as HTMLElement,
      container.querySelector('#djp-pdf-page-4') as HTMLElement,
    ].filter(Boolean)

    let isFirstPage = true

    for (const pageEl of pageElements) {
      // Collect row/block bottom boundaries in canvas pixel coordinates to avoid slicing through table rows
      const pageRect = pageEl.getBoundingClientRect()
      const breakPoints = Array.from(pageEl.querySelectorAll('tr'))
        .map(el => Math.round((el.getBoundingClientRect().bottom - pageRect.top) * renderScale))
        .filter(y => y > 0)
        .sort((a, b) => a - b)

      const canvas = await html2canvas(pageEl, {
        scale: renderScale,
        useCORS: true,
        logging: false,
        backgroundColor: '#ffffff',
      })

      // Standard A4 aspect ratio height in canvas pixels
      const pageCanvasHeight = Math.floor(canvas.width * (pdfHeight / pdfWidth))

      if (canvas.height <= pageCanvasHeight + 10) {
        // Fits comfortably on 1 A4 page
        if (!isFirstPage) {
          pdf.addPage()
        }
        const imgData = canvas.toDataURL('image/jpeg', 0.96)
        pdf.addImage(imgData, 'JPEG', 0, 0, pdfWidth, (canvas.height * pdfWidth) / canvas.width)
        isFirstPage = false
      } else {
        // Multi-page slice if content overflows standard page height (e.g. extensive activities list)
        let currentY = 0
        while (currentY < canvas.height - 20) {
          const remaining = canvas.height - currentY
          let currentChunkHeight = Math.min(pageCanvasHeight, remaining)

          if (remaining > pageCanvasHeight) {
            const maxY = currentY + pageCanvasHeight
            const safeBreak = breakPoints.filter(y => y > currentY + 40 && y <= maxY).pop()
            if (safeBreak !== undefined) {
              currentChunkHeight = safeBreak - currentY
            }
          }

          const sliceCanvas = document.createElement('canvas')
          sliceCanvas.width = canvas.width
          sliceCanvas.height = pageCanvasHeight
          const ctx = sliceCanvas.getContext('2d')
          if (ctx) {
            ctx.fillStyle = '#ffffff'
            ctx.fillRect(0, 0, sliceCanvas.width, sliceCanvas.height)
            ctx.drawImage(
              canvas,
              0, currentY, canvas.width, currentChunkHeight,
              0, 0, canvas.width, currentChunkHeight,
            )
          }

          if (!isFirstPage) {
            pdf.addPage()
          }
          const sliceImgData = sliceCanvas.toDataURL('image/jpeg', 0.96)
          pdf.addImage(sliceImgData, 'JPEG', 0, 0, pdfWidth, pdfHeight)
          isFirstPage = false

          currentY += currentChunkHeight
        }
      }
    }

    return pdf
  } finally {
    container.remove()
  }
}

// Download a single DJP PDF with filename matching job title
export async function downloadSingleDJPPdf(djp: DJPDetail): Promise<void> {
  const pdf = await buildDJPPdf(djp)
  const filename = `Distinct Job Profile - ${sanitizeJobTitleFilename(djp.job_title)}.pdf`
  pdf.save(filename)
}

// Batch download DJP documents
export async function batchDownloadDJPPdfs(
  items: JobTitleListItem[],
  apiBaseUrl: string,
  options: {
    mode: 'individual' | 'zip'
    onProgress?: (current: number, total: number, jobTitle: string) => void
  },
): Promise<void> {
  const total = items.length
  if (total === 0) return

  const zip = options.mode === 'zip' ? new JSZip() : null

  for (let i = 0; i < total; i++) {
    const item = items[i]
    if (options.onProgress) {
      options.onProgress(i + 1, total, item.job_title)
    }

    try {
      // Fetch full DJP detail
      const res = await fetch(`${apiBaseUrl}/api/pegawai/${item.id}`)
      if (!res.ok) throw new Error(`HTTP error ${res.status}`)
      const json = await res.json()
      if (!json.success || !json.data) throw new Error(json.message || 'Data tidak ditemukan')

      const detail: DJPDetail = json.data
      const pdf = await buildDJPPdf(detail)
      const baseName = `Distinct Job Profile - ${sanitizeJobTitleFilename(detail.job_title || item.job_title)}`
      const filename = `${baseName}.pdf`

      if (options.mode === 'zip' && zip) {
        const arrayBuffer = pdf.output('arraybuffer')
        // In case there are duplicate names, append index
        let uniqueName = filename
        let dupCounter = 1
        while (zip.file(uniqueName)) {
          uniqueName = `${baseName} (${dupCounter++}).pdf`
        }
        zip.file(uniqueName, arrayBuffer)
      } else {
        // Individual file download
        pdf.save(filename)
        // Delay to prevent browser throttling multi-downloads
        if (i < total - 1) {
          await new Promise(r => setTimeout(r, 400))
        }
      }
    } catch (err) {
      console.error(`Gagal memproses PDF untuk "${item.job_title}":`, err)
    }
  }

  if (options.mode === 'zip' && zip) {
    const content = await zip.generateAsync({ type: 'blob' })
    const zipFilename = `Dokumen_DJP_${new Date().toISOString().slice(0, 10)}.zip`
    const link = document.createElement('a')
    link.href = URL.createObjectURL(content)
    link.download = zipFilename
    document.body.appendChild(link)
    link.click()
    link.remove()
    URL.revokeObjectURL(link.href)
  }
}
// coded by: Hita Pradipta Heroestyo
