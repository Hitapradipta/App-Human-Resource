import { computed } from 'vue'

export function useUserScope() {
  const userData = useCookie<any>('userData')

  const parsedUser = computed(() => {
    if (!userData.value) return null
    return typeof userData.value === 'string' ? JSON.parse(userData.value) : userData.value
  })

  const userNip = computed(() => {
    return String(parsedUser.value?.nip || parsedUser.value?.nik || '').trim()
  })

  const isSuperAdmin = computed(() => {
    if (!parsedUser.value) return false
    const role = String(parsedUser.value.role || '').toLowerCase()
    const roleId = Number(parsedUser.value.role_id)
    const username = String(parsedUser.value.username || '').toLowerCase()

    return roleId === 1 || role.includes('super admin') || username === 'superadmin' || username === 'admin'
  })

  const isSdmOrAdmin = computed(() => {
    if (isSuperAdmin.value) return true
    if (!parsedUser.value) return false
    const divisi = String(parsedUser.value.divisi || '').toLowerCase()

    return divisi.includes('sumber daya manusia') || divisi.includes('sdm')
  })

  const matchesUserNip = (itemNip?: string | number | null) => {
    if (isSdmOrAdmin.value) return true
    if (!userNip.value) return false

    return String(itemNip || '').trim() === userNip.value
  }

  return {
    parsedUser,
    userNip,
    isSuperAdmin,
    isSdmOrAdmin,
    matchesUserNip,
  }
}
