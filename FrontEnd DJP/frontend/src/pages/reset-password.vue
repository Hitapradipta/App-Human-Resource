<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { themeConfig } from '@themeConfig'
import { supabase, isSupabaseConfigured } from '@/utils/supabase'

definePage({
  meta: {
    layout: 'blank',
    public: true,
  },
})

const router = useRouter()

const isValidatingToken = ref(true)
const isTokenValid = ref(false)
const userEmail = ref('')
const errorMessage = ref('')

const newPassword = ref('')
const confirmPassword = ref('')
const isPasswordVisible = ref(false)
const isSubmitting = ref(false)
const isSuccess = ref(false)

const snackbar = ref({
  show: false,
  message: '',
  color: 'success',
})

const showToast = (message: string, color: 'success' | 'error' = 'success') => {
  snackbar.value = { show: true, message, color }
}

const verifyToken = async () => {
  if (!isSupabaseConfigured || !supabase) {
    isValidatingToken.value = false
    isTokenValid.value = false
    errorMessage.value = 'Konfigurasi Supabase belum diisi di .env'
    return
  }

  try {
    const { data, error } = await supabase.auth.getSession()
    if (error) {
      isTokenValid.value = false
      errorMessage.value = error.message || 'Tautan reset password sudah kedaluwarsa atau tidak valid.'
    } else if (data.session) {
      isTokenValid.value = true
      userEmail.value = data.session.user?.email || ''
    } else {
      supabase.auth.onAuthStateChange((event, session) => {
        if (event === 'PASSWORD_RECOVERY' && session) {
          isTokenValid.value = true
          userEmail.value = session.user?.email || ''
          isValidatingToken.value = false
        }
      })
      setTimeout(() => {
        if (!isTokenValid.value) {
          isValidatingToken.value = false
          errorMessage.value = 'Tautan reset password tidak valid atau sudah kedaluwarsa.'
        }
      }, 1500)
      return
    }
  } catch (err) {
    isTokenValid.value = false
    errorMessage.value = 'Gagal memverifikasi tautan reset password.'
  } finally {
    isValidatingToken.value = false
  }
}

const validatePasswordRules = (pwd: string) => {
  if (!pwd || pwd.length < 12) {
    return 'Password minimal 12 karakter'
  }
  if (!/\d/.test(pwd)) {
    return 'Password harus mengandung minimal 1 angka (0-9)'
  }
  if (!/[!@#$%^&*()_+\-=\[\]{}|;':",./<>?`~\\]/.test(pwd)) {
    return 'Password harus mengandung minimal 1 karakter spesial (!@#$%^&*...)'
  }
  return true
}

const handleResetSubmit = async () => {
  const ruleCheck = validatePasswordRules(newPassword.value)
  if (ruleCheck !== true) {
    showToast(ruleCheck, 'error')
    return
  }
  if (newPassword.value !== confirmPassword.value) {
    showToast('Konfirmasi password tidak cocok', 'error')
    return
  }

  isSubmitting.value = true
  try {
    if (!supabase) {
      showToast('Konfigurasi Supabase belum tersedia', 'error')
      return
    }
    const { error } = await supabase.auth.updateUser({
      password: newPassword.value,
    })
    if (!error) {
      isSuccess.value = true
      showToast('Password berhasil diperbarui!', 'success')
      setTimeout(() => {
        router.push('/login')
      }, 2500)
    } else {
      showToast(error.message || 'Gagal mengubah password', 'error')
    }
  } catch (err) {
    showToast('Terjadi kesalahan saat memproses reset password', 'error')
  } finally {
    isSubmitting.value = false
  }
}

onMounted(() => {
  verifyToken()
})
</script>

<template>
  <div class="auth-wrapper d-flex align-center justify-center pa-4">
    <VCard class="auth-card pa-4 rounded-xl" max-width="460">
      <VCardItem class="justify-center text-center">
        <VAvatar color="primary" variant="tonal" size="52" class="mb-2">
          <VIcon icon="tabler-key" size="30" color="primary" />
        </VAvatar>
        <h3 class="text-h5 font-weight-bold mb-1">
          Buat Password Baru
        </h3>
        <p class="text-caption text-medium-emphasis mb-0">
          Human Resource &bull; PT Sarana Multigriya Finansial (Persero)
        </p>
      </VCardItem>

      <VCardText class="pt-3">
        <!-- State 1: Checking Token -->
        <div v-if="isValidatingToken" class="text-center py-6">
          <VProgressCircular indeterminate size="36" color="primary" />
          <div class="text-caption text-medium-emphasis mt-2">Memverifikasi tautan reset password...</div>
        </div>

        <!-- State 2: Invalid Token -->
        <div v-else-if="!isTokenValid" class="py-4">
          <VAlert type="error" variant="tonal" class="mb-4">
            <div class="font-weight-bold mb-1">Tautan Tidak Valid</div>
            <div class="text-caption">{{ errorMessage }}</div>
          </VAlert>
          <VBtn block color="primary" @click="router.push('/login')">
            Kembali ke Halaman Login
          </VBtn>
        </div>

        <!-- State 3: Reset Form Success -->
        <div v-else-if="isSuccess" class="py-4 text-center">
          <VIcon icon="tabler-circle-check" size="56" color="success" class="mb-2" />
          <h4 class="text-h6 font-weight-bold text-success mb-2">Password Berhasil Diperbarui!</h4>
          <p class="text-caption text-medium-emphasis mb-4">
            Password akun Anda telah berhasil diperbarui ke database. Anda akan dialihkan ke halaman login...
          </p>
          <VBtn block color="primary" @click="router.push('/login')">
            Login Sekarang
          </VBtn>
        </div>

        <!-- State 4: Form Input Password Baru -->
        <div v-else>
          <div class="text-caption text-medium-emphasis mb-3 pa-2 bg-slate-50 rounded-lg border">
            Membuat password baru untuk akun email: <strong>{{ userEmail }}</strong>
          </div>

          <!-- Password Policy Hint -->
          <div class="text-caption text-primary mb-4 pa-2 rounded-lg border border-primary" style="background-color: rgba(var(--v-theme-primary), 0.04);">
            <div class="font-weight-bold mb-1">Ketentuan Keamanan Password:</div>
            <ul class="ps-4 mb-0">
              <li>Minimal <strong>12 karakter</strong></li>
              <li>Mengandung minimal <strong>1 angka</strong> (0-9)</li>
              <li>Mengandung minimal <strong>1 karakter spesial</strong> (contoh: !@#$%^&*_-)</li>
            </ul>
          </div>

          <VForm @submit.prevent="handleResetSubmit">
            <AppTextField
              v-model="newPassword"
              label="Password Baru *"
              placeholder="Minimal 12 karakter, ada angka & simbol..."
              :type="isPasswordVisible ? 'text' : 'password'"
              :append-inner-icon="isPasswordVisible ? 'tabler-eye-off' : 'tabler-eye'"
              class="mb-4"
              @click:append-inner="isPasswordVisible = !isPasswordVisible"
            />

            <AppTextField
              v-model="confirmPassword"
              label="Konfirmasi Password Baru *"
              placeholder="Ulangi password baru..."
              :type="isPasswordVisible ? 'text' : 'password'"
              class="mb-6"
            />

            <VBtn block type="submit" color="primary" :loading="isSubmitting">
              Simpan & Perbarui Password
            </VBtn>
          </VForm>
        </div>
      </VCardText>
    </VCard>

    <!-- Snackbar -->
    <VSnackbar v-model="snackbar.show" :color="snackbar.color" timeout="3000" location="top right">
      {{ snackbar.message }}
    </VSnackbar>
  </div>
</template>

<style scoped>
.auth-wrapper {
  min-height: 100vh;
  background-color: rgba(var(--v-theme-on-surface), 0.02);
}
.bg-slate-50 {
  background-color: rgba(var(--v-theme-on-surface), 0.04);
}
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
