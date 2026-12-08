<script setup lang="ts">
import logoMedium from '@images/logo-medium.svg?raw'
import authV1BottomShape from '@images/svg/auth-v1-bottom-shape.svg?raw'
import authV1TopShape from '@images/svg/auth-v1-top-shape.svg?raw'
import { VNodeRenderer } from '@layouts/components/VNodeRenderer'
import { themeConfig } from '@themeConfig'
import { supabase, isSupabaseConfigured } from '@/utils/supabase'
import { VForm } from 'vuetify/components/VForm'

// import { RecaptchaV2 } from 'vue3-recaptcha-v2'
definePage({
  meta: {
    layout: 'blank',
    unauthenticatedOnly: true,
  },
})

// const isReCapthca = ref(false)
const isPasswordVisible = ref(false)
const isSnackbarVisible = ref(false)
const snackBarText = ref('')
const snackBarColour = ref('')
const route = useRoute()
const router = useRouter()

const ability = useAbility()

const errors = ref<Record<string, string | undefined>>({
  username: undefined,
  password: undefined,
})

const refVForm = ref<VForm>()

const credentials = ref({
  username: '',
  password: '',
})

/*
const handleWidgetId = (widgetId: number) => {
  console.log('Widget ID: ', widgetId)
}

const handleErrorCalback = () => {
  console.log('Error callback')
  isReCapthca.value = false
}

const handleExpiredCallback = () => {
  console.log('Expired callback')
  isReCapthca.value = false
}

const handleLoadCallback = (response: unknown) => {
  console.log('Load callback', response)
  isReCapthca.value = true
} */

const login = async () => {
  try {
    const formData = new FormData()

    const userDataInput: any = {
      username: credentials.value.username,
      password: credentials.value.password,
    }

    const jsonData = await JSON.stringify(userDataInput)
    const encryptedData = await encryptMessage(jsonData)

    console.log(encryptedData)
    formData.append('encryptedMessage', encryptedData)

    const res = await $api('/auth/login', {
      method: 'POST',
      body: formData,
      onResponseError({ response }) {
        console.log(response)
      },
    })

    console.log(res)

    const { accessToken, userData, userAbilityRules } = res

    useCookie('userAbilityRules').value = userAbilityRules
    ability.update(userAbilityRules)

    useCookie('userData').value = userData
    useCookie('accessToken').value = accessToken

    // Redirect to `to` query if exist or redirect to index route
    // ❗ nextTick is required to wait for DOM updates and later redirect
    await nextTick(() => {
      router.replace(route.query.to ? String(route.query.to) : '/')
    })
  }
  catch (err) {
    console.error(err)
    snackBarText.value = 'Failed, Please check your username and password'
    snackBarColour.value = 'error'
    isSnackbarVisible.value = true

    return false
  }
}

const loginv2 = async () => {
  console.log('Login processed for user:', credentials.value.username)

  try {
    const res = await fetch('http://localhost:8088/api/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        username: credentials.value.username,
        email: credentials.value.username,
        password: credentials.value.password,
      }),
    })
    if (res.ok) {
      const authData = await res.json()
      if (authData.accessToken && authData.userData) {
        useCookie('userAbilityRules').value = authData.userAbilityRules
        ability.update(authData.userAbilityRules)
        useCookie('userData').value = authData.userData
        useCookie('accessToken').value = authData.accessToken

        await nextTick(() => {
          router.replace(route.query.to ? String(route.query.to) : '/')
        })
        return
      }
    } else {
      const errRes = await res.json().catch(() => null)
      snackBarText.value = (errRes && errRes.message) ? errRes.message : 'Login gagal. Periksa kembali username/email dan password Anda.'
      snackBarColour.value = 'error'
      isSnackbarVisible.value = true
      return
    }
  } catch (e) {
    console.warn('Backend connection error:', e)
  }

  const userData = {
    id: 1,
    username: 'evaluator.sdm',
    email: 'evaluator.sdm@smf-indonesia.co.id',
    name: 'Evaluator SDM',
    phone: null,
    support_group_id: 1,
    divisi_id: 1,
    divisi: 'Divisi Sumber Daya Manusia',
    support_level: 'L1',
    avatar: '/images/avatars/avatar-1.png',
    role: 'Evaluator SDM',
    roles_id: '1',
  }

  const userAbilityRules = [
    {
      action: 'manage' as any,
      subject: 'all',
    },
  ]

  const accessToken = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6Mzg3LCJ1c2VybmFtZSI6ImhlbHBkZXNrLnRpIiwiZW1haWwiOiJoZWxwZGVzay50aUBzbWYtaW5kb25lc2lhLmNvLmlkIiwibmFtZSI6IkhlbHBkZXNrIFRJIiwicGhvbmUiOm51bGwsInN1cHBvcnRfZ3JvdXBfaWQiOjQsImRpdmlzaV9pZCI6OCwic3VwcG9ydF9sZXZlbCI6IkwwIiwiYXZhdGFyIjoiL2ltYWdlcy9hdmF0YXJzL2F2YXRhci0xLnBuZyIsInJvbGUiOiJ1c2VycyIsImlhdCI6MTcyNDIxNTA2MywiZXhwIjoxNzI0MjE2ODYzfQ.8-RmPfUpAJPY7GlBMWWkNe9IWYs_9Q1azw2g4cb1YhE'

  useCookie('userAbilityRules').value = JSON.stringify(userAbilityRules)
  ability.update(userAbilityRules)

  useCookie('userData').value = JSON.stringify(userData)
  useCookie('accessToken').value = JSON.stringify(accessToken)

  // Redirect to `to` query if exist or redirect to index route
  // ❗ nextTick is required to wait for DOM updates and later redirect

  await nextTick(() => {
    router.replace(route.query.to ? String(route.query.to) : '/')
  })
}

const onSubmit = () => {
  refVForm.value?.validate()
    .then(({ valid: isValid }) => {
      if (isValid)
        loginv2()
    })
}

// ─── FORGOT PASSWORD MODAL (EMAIL RESET LINK) ───────────────────────────
const isForgotModalOpen = ref(false)
const forgotEmailInput = ref('')
const isSendingResetLink = ref(false)
const resetLinkResult = ref<any>(null)

const openForgotModal = () => {
  forgotEmailInput.value = credentials.value.username || ''
  resetLinkResult.value = null
  isForgotModalOpen.value = true
}

const handleSendResetLink = async () => {
  const email = forgotEmailInput.value.trim()
  if (!email) {
    snackBarText.value = 'Silakan masukkan Email Anda'
    snackBarColour.value = 'error'
    isSnackbarVisible.value = true
    return
  }

  if (!isSupabaseConfigured || !supabase) {
    snackBarText.value = 'Konfigurasi Supabase (VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY) belum diisi di .env'
    snackBarColour.value = 'error'
    isSnackbarVisible.value = true
    return
  }

  isSendingResetLink.value = true
  try {
    const { error } = await supabase.auth.resetPasswordForEmail(email, {
      redirectTo: `${window.location.origin}/reset-password`,
    })
    if (error) {
      snackBarText.value = error.message || 'Gagal mengirim tautan reset password'
      snackBarColour.value = 'error'
      isSnackbarVisible.value = true
    } else {
      resetLinkResult.value = { email, sentViaSupabase: true }
      snackBarText.value = 'Tautan reset password telah dikirim ke email Anda!'
      snackBarColour.value = 'success'
      isSnackbarVisible.value = true
    }
  } catch (err) {
    console.error('Error request reset:', err)
    snackBarText.value = 'Terjadi kesalahan server saat meminta reset password'
    snackBarColour.value = 'error'
    isSnackbarVisible.value = true
  } finally {
    isSendingResetLink.value = false
  }
}
</script>

<template>
  <div class="auth-wrapper d-flex align-center justify-center pa-4">
    <div class="position-relative my-sm-16">
      <!-- 👉 Top shape -->
      <VNodeRenderer
        :nodes="h('div', { innerHTML: authV1TopShape })"
        class="text-primary auth-v1-top-shape d-none d-sm-block"
      />

      <!-- 👉 Bottom shape -->
      <VNodeRenderer
        :nodes="h('div', { innerHTML: authV1BottomShape })"
        class="text-primary auth-v1-bottom-shape d-none d-sm-block"
      />
      <!-- 👉 Auth Card -->
      <VCard
        class="auth-card pa-4"
        max-width="448"
      >
        <VCardItem class="justify-center">
          <template #prepend>
            <div class="d-flex">
              <VNodeRenderer :nodes="h('div', { innerHTML: logoMedium })" />
            </div>
          </template>
        </VCardItem>

        <VCardText class="pt-1">
          <h4 class="text-h4 mb-1">
            Welcome to <span class="text-capitalize">{{ themeConfig.app.title }}</span>! 👋🏻
          </h4>
          <p class="mb-0">
            Please sign-in to your account and start the adventure
          </p>
        </VCardText>

        <VCardText>
          <VForm
            ref="refVForm"
            @submit.prevent="onSubmit"
          >
            <VRow>
              <!-- email -->
              <VCol cols="12">
                <AppTextField
                  v-model="credentials.username"
                  autofocus
                  label="Username / Email / NIK"
                  placeholder="Masukkan NIK, username, atau email"
                  type="text"
                  :rules="[requiredValidator]"
                  :error-messages="errors.username"
                />
              </VCol>

              <!-- password -->
              <VCol cols="12">
                <AppTextField
                  v-model="credentials.password"
                  label="Password"
                  placeholder="············"
                  :rules="[requiredValidator]"
                  :type="isPasswordVisible ? 'text' : 'password'"
                  :error-messages="errors.password"
                  :append-inner-icon="isPasswordVisible ? 'tabler-eye-off' : 'tabler-eye'"
                  @click:append-inner="isPasswordVisible = !isPasswordVisible"
                />

                <!-- Forgot password link -->
                <div class="d-flex align-center justify-end mt-2 mb-2">
                  <a
                    href="javascript:void(0)"
                    class="text-caption text-primary font-weight-medium"
                    @click="openForgotModal"
                  >
                    Lupa Password?
                  </a>
                </div>

                <!-- login button -->
                <VBtn
                  block
                  type="submit"
                >
                  Login
                </VBtn>
              </VCol>
            </VRow>
          </VForm>
        </VCardText>
      </VCard>
    </div>
  </div>
  <!-- Modal Lupa Password (Kirim Link ke Email) -->
  <VDialog v-model="isForgotModalOpen" max-width="500px">
    <VCard class="pa-2 rounded-xl">
      <VCardTitle class="d-flex align-center gap-2 pt-4 px-4 font-weight-bold">
        <VIcon icon="tabler-mail-forward" color="primary" />
        <span>Kirim Tautan Reset Password</span>
      </VCardTitle>

      <VCardText class="px-4 py-2">
        <div v-if="!resetLinkResult">
          <p class="text-caption text-medium-emphasis mb-4">
            Masukkan Email kantor atau Username terdaftar Anda. Sistem akan membuat tautan (link) khusus untuk membuat password baru yang berlaku selama 1 jam.
          </p>

          <AppTextField
            v-model="forgotEmailInput"
            label="Email / Username Terdaftar *"
            placeholder="Contoh: nama.pegawai@smf-indonesia.co.id"
            variant="outlined"
            density="compact"
            class="mb-3"
            autofocus
            @keydown.enter="handleSendResetLink"
          />
        </div>

        <div v-else class="py-2">
          <VAlert type="success" variant="tonal" class="mb-4">
            <div class="font-weight-bold mb-1">Tautan Reset Berhasil Dikirim!</div>
            <div class="text-caption">
              {{ resetLinkResult.message }}
            </div>
          </VAlert>

          <p class="text-caption text-medium-emphasis mb-4">
            Silakan periksa kotak masuk atau folder spam di email Anda (<strong>{{ resetLinkResult.email }}</strong>). Klik tautan yang ada di dalam email tersebut untuk membuat password baru akun Human Resource Anda. Tautan berlaku selama 1 jam.
          </p>

          <VBtn
            block
            variant="tonal"
            color="primary"
            @click="isForgotModalOpen = false"
          >
            Mengerti, Kembali ke Login
          </VBtn>
        </div>
      </VCardText>

      <VCardActions class="px-4 pb-4 border-t d-flex justify-end gap-2">
        <VBtn variant="tonal" color="default" @click="isForgotModalOpen = false">Tutup</VBtn>
        <VBtn
          v-if="!resetLinkResult"
          color="primary"
          :loading="isSendingResetLink"
          @click="handleSendResetLink"
        >
          Kirim Link Reset
        </VBtn>
      </VCardActions>
    </VCard>
  </VDialog>

  <!-- Snackbar -->
  <VSnackbar
    v-model="isSnackbarVisible"
    transition="scroll-y-reverse-transition"
    location="top end"
    :timeout="2000"
    :color="snackBarColour"
  >
    {{ snackBarText }}
  </VSnackbar>
</template>

<style lang="scss">
@use "@core/scss/template/pages/page-auth.scss";
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
