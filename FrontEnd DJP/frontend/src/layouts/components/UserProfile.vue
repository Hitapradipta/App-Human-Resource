<script setup lang="ts">
import { PerfectScrollbar } from 'vue3-perfect-scrollbar'

const router = useRouter()
const ability = useAbility()

// TODO: Get type from backend
const userData = useCookie<any>('userData')
const accessToken = useCookie<any>('accessToken')
const userAbilityRules = useCookie<any>('userAbilityRules')

const parsedUser = computed(() => {
  if (!userData.value) return null
  return typeof userData.value === 'string' ? JSON.parse(userData.value) : userData.value
})

const initials = computed(() => {
  const name = parsedUser.value?.name || parsedUser.value?.full_name || parsedUser.value?.username || 'SDM'
  const parts = name.trim().split(/\s+/)
  if (parts.length >= 2) {
    return (parts[0][0] + parts[1][0]).toUpperCase()
  }
  return name.slice(0, 2).toUpperCase()
})

const logout = async () => {
  userData.value = null
  accessToken.value = null
  userAbilityRules.value = null

  // Redirect to login page
  await router.push('/login')

  // Reset ability to initial ability
  ability.update([])
  router.go(0)
}

const userProfileList = [
  { type: 'navItem', icon: 'tabler-logout', title: 'Logout', to: undefined as any, onClick: logout },
]
</script>

<template>
  <VBadge
    dot
    bordered
    location="bottom right"
    offset-x="3"
    offset-y="3"
    color="success"
  >
    <VAvatar
      size="36"
      color="primary"
      class="me-1"
      style="cursor: pointer"
    >
      <span class="text-white font-weight-bold" style="font-size: 12px; letter-spacing: 0.5px;">{{ initials }}</span>

      <VMenu
        activator="parent"
        width="280"
        location="bottom end"
        offset="14px"
      >
        <VList>
          <VListItem>
            <template #prepend>
              <VListItemAction start>
                <VBadge
                  dot
                  location="bottom right"
                  offset-x="3"
                  offset-y="3"
                  color="success"
                  bordered
                >
                  <VAvatar
                    size="40"
                    color="primary"
                    class="me-2"
                  >
                    <span class="text-white font-weight-bold" style="font-size: 13px;">{{ initials }}</span>
                  </VAvatar>
                </VBadge>
              </VListItemAction>
            </template>

            <VListItemTitle class="font-weight-bold text-body-1">
              {{ parsedUser?.name || parsedUser?.full_name || parsedUser?.username || 'Evaluator SDM' }}
            </VListItemTitle>
            <VListItemSubtitle v-if="parsedUser?.nik" class="text-caption text-medium-emphasis">
              NIK: {{ parsedUser.nik }}
            </VListItemSubtitle>
          </VListItem>

          <VDivider class="my-2" />

          <!-- User Details (Jabatan, Divisi, Jenjang) -->
          <div class="px-4 py-2 text-caption">
            <div class="mb-2">
              <span class="text-disabled d-block" style="font-size: 10px; text-transform: uppercase; letter-spacing: 0.5px;">Jabatan / Fungsi Kerja</span>
              <span class="font-weight-medium text-high-emphasis">
                {{ parsedUser?.jabatan || parsedUser?.job_title || parsedUser?.fungsi_kerja || '-' }}
              </span>
            </div>
            <div class="mb-2">
              <span class="text-disabled d-block" style="font-size: 10px; text-transform: uppercase; letter-spacing: 0.5px;">Divisi</span>
              <span class="font-weight-medium text-high-emphasis">
                {{ parsedUser?.divisi || '-' }}
              </span>
            </div>
            <div class="d-flex align-center gap-x-2 mt-2">
              <VChip
                v-if="parsedUser?.jenjang"
                size="x-small"
                color="info"
                variant="tonal"
              >
                {{ parsedUser.jenjang }}
              </VChip>
              <VChip
                v-if="parsedUser?.role"
                size="x-small"
                color="primary"
                variant="tonal"
              >
                {{ parsedUser.role }}
              </VChip>
            </div>
          </div>

          <VDivider class="my-2" />

          <PerfectScrollbar :options="{ wheelPropagation: false }">
            <template
              v-for="item in userProfileList"
              :key="item.title"
            >
              <VListItem
                v-if="item.type === 'navItem'"
                :to="item.to"
                @click="item.onClick && item.onClick()"
              >
                <template #prepend>
                  <VIcon
                    class="me-2"
                    :icon="item.icon"
                    size="22"
                  />
                </template>

                <VListItemTitle>{{ item.title }}</VListItemTitle>
              </VListItem>

              <VDivider
                v-else
                class="my-2"
              />
            </template>
          </PerfectScrollbar>
        </VList>
      </VMenu>
    </VAvatar>
  </VBadge>
</template>
<!-- coded by: Hita Pradipta Heroestyo -->
