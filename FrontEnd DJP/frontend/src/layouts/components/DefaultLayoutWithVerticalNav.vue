<script lang="ts" setup>
import { djpNav } from '@/navigation/vertical'
import { themeConfig } from '@themeConfig'

// Components
import Footer from '@/layouts/components/Footer.vue'
import NavbarThemeSwitcher from '@/layouts/components/NavbarThemeSwitcher.vue'
import UserProfile from '@/layouts/components/UserProfile.vue'
import NavBarI18n from '@core/components/I18n.vue'

// @layouts plugin
import { VerticalNavLayout } from '@layouts'

// Create a reactive reference to hold the current time
const currentTime = ref('')
const userData = useCookie<any>('userData')
const parsedUser = computed(() => {
  if (!userData.value) return null
  return typeof userData.value === 'string' ? JSON.parse(userData.value) : userData.value
})
const userName = computed(() => parsedUser.value?.name || parsedUser.value?.full_name || parsedUser.value?.username || 'Evaluator SDM')
const userNik = computed(() => parsedUser.value?.nik || '')
const userJabatan = computed(() => parsedUser.value?.jabatan || parsedUser.value?.job_title || parsedUser.value?.fungsi_kerja || '')
const userDivisi = computed(() => parsedUser.value?.divisi || 'Divisi Sumber Daya Manusia')
const userJenjang = computed(() => parsedUser.value?.jenjang || parsedUser.value?.role || '')

// Update the current time every second
const updateTime = () => {
  const now = new Date()
  const timeString = now.toLocaleTimeString()

  // Mengambil bagian pertama waktu hingga sebelum detik
  const timeWithoutSeconds = timeString.slice(0, timeString.lastIndexOf(':'))

  // Mendapatkan AM atau PM
  const amOrPm = now.getHours() >= 12 ? 'PM' : 'AM'

  // Gabungkan waktu tanpa detik dengan AM atau PM
  currentTime.value = `${timeWithoutSeconds} ${amOrPm}`
}

onMounted(() => {
  updateTime()

  const intervalId = setInterval(updateTime, 1000)

  // Membersihkan interval ketika komponen di-unmounted
  onUnmounted(() => clearInterval(intervalId))
})

// SECTION: Loading Indicator
const isFallbackStateActive = ref(false)
const refLoadingIndicator = ref<any>(null)

// watching if the fallback state is active and the refLoadingIndicator component is available
watch([isFallbackStateActive, refLoadingIndicator], () => {
  if (isFallbackStateActive.value && refLoadingIndicator.value)
    refLoadingIndicator.value.fallbackHandle()

  if (!isFallbackStateActive.value && refLoadingIndicator.value)
    refLoadingIndicator.value.resolveHandle()
}, { immediate: true })

// !SECTION

const pendingDJPCount = ref(0)
const customUserPermissions = ref<string[]>([])

const fetchCustomPermissions = async () => {
  if (!parsedUser.value?.id) return
  try {
    const res = await fetch(`http://localhost:8088/api/admin/users/permissions?user_id=${parsedUser.value.id}`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data)) {
      customUserPermissions.value = json.data
    }
  } catch {
    customUserPermissions.value = []
  }
}

const fetchPendingDJPCount = async () => {
  try {
    const params = new URLSearchParams()
    if (parsedUser.value?.divisi) params.set('divisi', parsedUser.value.divisi)
    if (parsedUser.value?.role) params.set('role', parsedUser.value.role)
    if (parsedUser.value?.jenjang) params.set('jenjang', parsedUser.value.jenjang)
    if (parsedUser.value?.username) params.set('username', parsedUser.value.username)

    const res = await fetch(`http://localhost:8088/api/djp/pending-approvals?${params.toString()}`)
    const json = await res.json()
    if (json.success && Array.isArray(json.data)) {
      pendingDJPCount.value = json.data.length
    } else {
      pendingDJPCount.value = 0
    }
  } catch {
    pendingDJPCount.value = 0
  }
}

onMounted(() => {
  fetchPendingDJPCount()
  fetchCustomPermissions()
})

const isSuperAdmin = computed(() => {
  if (!parsedUser.value) return false
  const role = String(parsedUser.value.role || '').toLowerCase()
  const roleId = Number(parsedUser.value.role_id)
  const username = String(parsedUser.value.username || '').toLowerCase()

  return roleId === 1 || role.includes('super admin') || username === 'superadmin' || username === 'admin'
})

const isSdmOrAdmin = computed(() => {
  if (!parsedUser.value) return false
  const role = String(parsedUser.value.role || '').toLowerCase()
  const roleId = Number(parsedUser.value.role_id)
  const username = String(parsedUser.value.username || '').toLowerCase()
  const divisi = String(parsedUser.value.divisi || '').toLowerCase()

  if (roleId === 1 || role.includes('super admin') || username === 'superadmin' || username === 'admin') {
    return true
  }
  if (divisi.includes('sumber daya manusia') || divisi.includes('sdm')) {
    return true
  }
  return false
})

const isMenuAllowed = (code: string, fallbackDefault: boolean) => {
  if (isSdmOrAdmin.value) return true
  if (customUserPermissions.value.length > 0) {
    return customUserPermissions.value.includes(code)
  }
  return fallbackDefault
}

const navItems = computed(() => {
  const isAdminOrSdm = isSdmOrAdmin.value

  return djpNav
    .map(item => {
      // 1. If section / item is 'Realisasi & Training'
      if (item.title === 'Realisasi & Training') {
        if (!isMenuAllowed('realisasi-training', false)) return null
      }

      // ADMIN menu: filter children by role (Manajemen Akses User for Super Admin & SDM, Log History only for Super Admin)
      if (item.title === 'ADMIN' && item.children) {
        const filteredAdminChildren = item.children.filter(child => {
          if (child.title === 'Manajemen Akses User') {
            return isMenuAllowed('user-access-management', false)
          }
          if (child.title === 'Log History' || child.title === 'Data Karyawan') {
            return isSuperAdmin.value
          }
          return true
        })
        if (filteredAdminChildren.length === 0) return null
        return {
          ...item,
          children: filteredAdminChildren,
        }
      }

      // 2. If item is 'DJP'
      if (item.title === 'DJP' && item.children) {
        const filteredDjpChildren = item.children.map(group => {
          if (group.title === 'Master Data DJP') {
            if (!isMenuAllowed('djp-master', true)) return null
          }

          if (group.children) {
            const filteredGroupChildren = group.children.filter(child => {
              const rName = (child.to as any)?.name
              if (rName === 'transaksi-input-djp') {
                return isMenuAllowed('djp-input', true)
              }
              if (rName === 'transaksi-assignment-tju') {
                return isMenuAllowed('djp-assignment-tju', false)
              }
              if (rName === 'transaksi-inbox-mca') {
                return isMenuAllowed('djp-inbox-mca', true)
              }
              return true
            })
            return {
              ...group,
              children: filteredGroupChildren,
            }
          }
          if (group.to && (group.to as any).name === 'monitoring-cetak-dokumen') {
            if (!isMenuAllowed('djp-dokumen', true)) return null
          }
          return group
        }).filter(Boolean)

        return {
          ...item,
          children: filteredDjpChildren,
        }
      }

      // 3. If item is 'People Report'
      if (item.title === 'People Report' && item.children) {
        const filteredReportChildren = item.children.filter(child => {
          const routeName = (child.to as any)?.name
          if (routeName === 'people-report-dashboard') {
            return isMenuAllowed('people-report-dashboard', true)
          }
          if (routeName === 'people-report-master') {
            return isMenuAllowed('people-report-master', false)
          }
          if (routeName === 'shl-assessment') {
            return isMenuAllowed('people-report-shl', false)
          }
          return true
        })
        return {
          ...item,
          children: filteredReportChildren,
        }
      }

      // Badging for inbox MCA
      if ('to' in item && item.to && (item.to as any).name === 'transaksi-inbox-mca') {
        return {
          ...item,
          badgeContent: pendingDJPCount.value > 0 ? String(pendingDJPCount.value) : undefined,
          badgeClass: 'bg-warning',
        }
      }

      return item
    })
    .filter(Boolean) as any[]
})

</script>

<template>
  <VerticalNavLayout :nav-items="navItems">
    <!-- 👉 navbar -->
    <template #navbar="{ toggleVerticalOverlayNavActive }">
      <div class="d-flex h-100 align-center">
        <IconBtn
          id="vertical-nav-toggle-btn"
          class="ms-n3 d-lg-none"
          @click="toggleVerticalOverlayNavActive(true)"
        >
          <VIcon
            size="26"
            icon="tabler-menu-2"
          />
        </IconBtn>

        <div class="d-flex align-center gap-x-2 text-medium-emphasis ms-2">
          <VIcon
            icon="tabler-clock"
            size="18"
            class="text-medium-emphasis"
          />
          <span class="text-body-2 font-weight-medium">
            {{ currentTime }} | PT Sarana Multigriya Finansial (Persero)
          </span>
        </div>

        <VSpacer />

        <div class="mr-4 text-end d-none d-sm-flex flex-column justify-center">
          <div class="d-flex align-center justify-end gap-x-2">
            <span class="font-weight-bold text-body-2 text-high-emphasis" style="line-height: 1.2;">
              {{ userName }}
            </span>
            <VChip
              v-if="userJenjang"
              size="x-small"
              color="primary"
              variant="tonal"
              class="font-weight-semibold"
              style="height: 18px; font-size: 10px;"
            >
              {{ userJenjang }}
            </VChip>
          </div>
          <span class="text-caption text-medium-emphasis" style="font-size: 11px; line-height: 1.3;">
            <span v-if="userJabatan" class="font-weight-medium text-primary">{{ userJabatan }}</span>
            <span v-if="userJabatan && userDivisi"> &bull; </span>
            <span>{{ userDivisi }}</span>
          </span>
          <span v-if="userNik" class="text-caption text-disabled" style="font-size: 10px;">
            NIK: {{ userNik }}
          </span>
        </div>

        <NavBarI18n
          v-if="themeConfig.app.i18n.enable && themeConfig.app.i18n.langConfig?.length"
          :languages="themeConfig.app.i18n.langConfig"
        />
        <NavbarThemeSwitcher class="me-2" />
        <UserProfile />
      </div>
    </template>

    <AppLoadingIndicator ref="refLoadingIndicator" />

    <!-- 👉 Pages -->

    <RouterView v-slot="{ Component }">
      <Suspense
        :timeout="0"
        @fallback="isFallbackStateActive = true"
        @resolve="isFallbackStateActive = false"
      >
        <Component :is="Component" />
      </Suspense>
    </RouterView>
    <!-- 👉 Footer -->
    <template #footer>
      <Footer />
    </template>
  </VerticalNavLayout>
</template>
<!-- coded by: Hita Pradipta Heroestyo -->
