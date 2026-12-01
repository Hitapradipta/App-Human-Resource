<script setup lang="ts">
import { computed } from 'vue'

export interface SOTreeNode {
  id: number
  name: string
  code: string
  description?: string
  level: 'Direksi' | 'Deputi Direktur' | 'Kepala Divisi' | 'Kepala Bagian' | 'Staf' | string
  depth: number
  parent_id: number | null
  parent_name?: string
  job_misi_id?: number | null
  children?: SOTreeNode[]
}

const props = defineProps<{
  node: SOTreeNode
  activeId: number | null
  expandedMap: Record<number, boolean>
  searchQuery: string
}>()

const emit = defineEmits<{
  (e: 'select', node: SOTreeNode): void
  (e: 'toggle', id: number): void
  (e: 'viewDjp', node: SOTreeNode): void
}>()

const hasChildren = computed(() => {
  return props.node.children && props.node.children.length > 0
})

const isExpanded = computed(() => {
  return props.expandedMap[props.node.id] !== false
})

const isMatchesSearch = computed(() => {
  if (!props.searchQuery) return false
  const q = props.searchQuery.toLowerCase().trim()
  return (
    props.node.name.toLowerCase().includes(q) ||
    (props.node.code && props.node.code.toLowerCase().includes(q))
  )
})

const isSelected = computed(() => {
  return props.activeId === props.node.id
})

// Level styling configuration
const levelConfig = computed(() => {
  switch (props.node.level) {
    case 'Direksi':
      return {
        headerBg: 'linear-gradient(135deg, #002B49 0%, #005690 100%)',
        badgeBg: '#F59E0B',
        badgeColor: '#FFFFFF',
        borderColor: '#005690',
        cardBg: '#FFFFFF',
        icon: 'tabler-crown',
      }
    case 'Deputi Direktur':
      return {
        headerBg: 'linear-gradient(135deg, #0E7490 0%, #0891B2 100%)',
        badgeBg: '#CFFAFE',
        badgeColor: '#0E7490',
        borderColor: '#0891B2',
        cardBg: '#FFFFFF',
        icon: 'tabler-shield-star',
      }
    case 'Kepala Divisi':
      return {
        headerBg: 'linear-gradient(135deg, #0F766E 0%, #14B8A6 100%)',
        badgeBg: '#CCFBF1',
        badgeColor: '#0F766E',
        borderColor: '#14B8A6',
        cardBg: '#FFFFFF',
        icon: 'tabler-building',
      }
    case 'Kepala Bagian':
      return {
        headerBg: 'linear-gradient(135deg, #D97706 0%, #F59E0B 100%)',
        badgeBg: '#FEF3C7',
        badgeColor: '#B45309',
        borderColor: '#F59E0B',
        cardBg: '#FFFFFF',
        icon: 'tabler-folder',
      }
    case 'Staf':
    default:
      return {
        headerBg: 'rgba(var(--v-theme-on-surface), 0.08)',
        badgeBg: 'rgba(var(--v-theme-on-surface), 0.12)',
        badgeColor: 'rgba(var(--v-theme-on-surface), var(--v-high-emphasis-opacity))',
        borderColor: 'rgba(var(--v-border-color), var(--v-border-opacity))',
        cardBg: 'rgb(var(--v-theme-surface))',
        icon: 'tabler-user',
      }
  }
})
</script>

<template>
  <div class="org-node-wrapper">
    <!-- Main Node Card -->
    <div
      class="org-card"
      :class="{
        'is-selected': isSelected,
        'is-matched': isMatchesSearch,
        'is-director': node.level === 'Direksi',
      }"
      :style="{ borderColor: isSelected ? '#005690' : levelConfig.borderColor }"
      @click="emit('select', node)"
    >
      <!-- Card Header -->
      <div
        class="org-card-header"
        :style="{ background: levelConfig.headerBg, color: node.level === 'Staf' ? 'rgba(var(--v-theme-on-surface), var(--v-high-emphasis-opacity))' : '#FFFFFF' }"
      >
        <div class="d-flex align-center justify-space-between w-100 gap-1">
          <span
            class="level-badge"
            :style="{ background: levelConfig.badgeBg, color: levelConfig.badgeColor }"
          >
            <VIcon :icon="levelConfig.icon" size="12" class="me-1" />
            {{ node.level }}
          </span>

          <span class="code-badge">
            {{ node.code }}
          </span>
        </div>
      </div>

      <!-- Card Body -->
      <div class="org-card-body">
        <h6 class="node-title mb-1" :title="node.name">
          {{ node.name }}
        </h6>

        <div v-if="node.parent_name" class="node-parent-name text-caption text-medium-emphasis">
          <VIcon icon="tabler-corner-down-right" size="13" class="me-1" />
          {{ node.parent_name }}
        </div>
      </div>

      <!-- Card Footer / Actions -->
      <div class="org-card-footer d-flex align-center justify-space-between pt-2">
        <!-- Toggle button if has children -->
        <button
          v-if="hasChildren"
          type="button"
          class="btn-toggle-children"
          :class="{ 'is-collapsed': !isExpanded }"
          @click.stop="emit('toggle', node.id)"
        >
          <VIcon
            :icon="isExpanded ? 'tabler-chevron-up' : 'tabler-chevron-down'"
            size="14"
          />
          <span>{{ node.children?.length }} Bawahan</span>
        </button>
        <div v-else class="text-caption text-disabled" style="font-size: 11px;">
          - Posisi Akhir -
        </div>

        <!-- Action icons -->
        <div class="d-flex align-center gap-1">
          <button
            v-if="node.job_misi_id"
            type="button"
            class="btn-action-icon djp-link"
            title="Buka Distinct Job Profile (DJP)"
            @click.stop="emit('viewDjp', node)"
          >
            <VIcon icon="tabler-file-text" size="15" />
          </button>
          <button
            type="button"
            class="btn-action-icon info-link"
            title="Detail Posisi"
            @click.stop="emit('select', node)"
          >
            <VIcon icon="tabler-info-circle" size="15" />
          </button>
        </div>
      </div>
    </div>

    <!-- Children connector & branches -->
    <div
      v-if="hasChildren && isExpanded"
      class="children-container"
    >
      <div class="tree-line-down"></div>
      <div class="children-row">
        <div
          v-for="child in node.children"
          :key="child.id"
          class="child-branch"
        >
          <div class="tree-line-to-child"></div>
          <OrgNode
            :node="child"
            :active-id="activeId"
            :expanded-map="expandedMap"
            :search-query="searchQuery"
            @select="(n) => emit('select', n)"
            @toggle="(id) => emit('toggle', id)"
            @view-djp="(n) => emit('viewDjp', n)"
          />
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.org-node-wrapper {
  display: flex;
  flex-direction: column;
  align-items: center;
  position: relative;
  padding: 0 8px;
}

.org-card {
  width: 250px;
  background: rgb(var(--v-theme-surface));
  border: 1.5px solid rgba(var(--v-border-color), var(--v-border-opacity));
  border-radius: 10px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
  transition: all 0.25s ease-in-out;
  cursor: pointer;
  overflow: hidden;
  position: relative;
  z-index: 2;
}

.org-card:hover {
  transform: translateY(-3px);
  box-shadow: 0 8px 20px rgba(0, 86, 144, 0.15);
  border-color: #005690 !important;
}

.org-card.is-selected {
  border-width: 2.5px !important;
  box-shadow: 0 0 0 4px rgba(0, 86, 144, 0.2), 0 8px 24px rgba(0, 86, 144, 0.25) !important;
}

.org-card.is-matched {
  box-shadow: 0 0 0 4px rgba(245, 158, 11, 0.4), 0 8px 20px rgba(245, 158, 11, 0.3) !important;
  border-color: #f59e0b !important;
  animation: pulse-border 1.5s infinite;
}

@keyframes pulse-border {
  0% { box-shadow: 0 0 0 3px rgba(245, 158, 11, 0.4); }
  50% { box-shadow: 0 0 0 7px rgba(245, 158, 11, 0.6); }
  100% { box-shadow: 0 0 0 3px rgba(245, 158, 11, 0.4); }
}

.org-card-header {
  padding: 6px 10px;
  font-size: 11px;
}

.level-badge {
  display: inline-flex;
  align-items: center;
  font-size: 10px;
  font-weight: 700;
  text-transform: uppercase;
  padding: 2px 6px;
  border-radius: 4px;
  letter-spacing: 0.3px;
}

.code-badge {
  font-size: 10px;
  font-family: monospace;
  opacity: 0.9;
  letter-spacing: -0.2px;
}

.org-card-body {
  padding: 10px 12px 6px;
  min-height: 52px;
}

.node-title {
  font-size: 12.5px;
  font-weight: 700;
  line-height: 1.35;
  color: rgba(var(--v-theme-on-surface), var(--v-high-emphasis-opacity));
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.node-parent-name {
  font-size: 11px;
  color: rgba(var(--v-theme-on-surface), var(--v-medium-emphasis-opacity));
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.org-card-footer {
  padding: 6px 12px 8px;
  border-top: 1px dashed rgba(var(--v-border-color), var(--v-border-opacity));
}

.btn-toggle-children {
  background: rgba(var(--v-theme-on-surface), 0.06);
  border: 1px solid rgba(var(--v-border-color), var(--v-border-opacity));
  color: #005690;
  font-size: 11px;
  font-weight: 600;
  border-radius: 6px;
  padding: 2px 8px;
  display: inline-flex;
  align-items: center;
  gap: 4px;
  cursor: pointer;
  transition: all 0.2s;
}

.btn-toggle-children:hover {
  background: #005690;
  color: #ffffff;
  border-color: #005690;
}

.btn-toggle-children.is-collapsed {
  background: rgba(245, 158, 11, 0.15);
  color: #f59e0b;
  border-color: rgba(245, 158, 11, 0.3);
}

.btn-action-icon {
  width: 24px;
  height: 24px;
  border-radius: 5px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  border: none;
  background: rgba(var(--v-theme-on-surface), 0.06);
  color: rgba(var(--v-theme-on-surface), var(--v-medium-emphasis-opacity));
  cursor: pointer;
  transition: all 0.2s;
}

.btn-action-icon.djp-link:hover {
  background: #e0f2fe;
  color: #0284c7;
}

.btn-action-icon.info-link:hover {
  background: #f1f5f9;
  color: #005690;
}

/* Tree Connecting Lines */
.children-container {
  display: flex;
  flex-direction: column;
  align-items: center;
  position: relative;
  width: 100%;
}

.tree-line-down {
  width: 2px;
  height: 24px;
  background-color: #94a3b8;
}

.children-row {
  display: flex;
  justify-content: center;
  position: relative;
  padding-top: 24px;
}

.child-branch {
  display: flex;
  flex-direction: column;
  align-items: center;
  position: relative;
}

.child-branch::before,
.child-branch::after {
  content: '';
  position: absolute;
  top: 0;
  height: 2px;
  background-color: #94a3b8;
  width: 50%;
}

.child-branch::before {
  left: 0;
}

.child-branch::after {
  right: 0;
}

.child-branch:first-child::before {
  display: none;
}

.child-branch:last-child::after {
  display: none;
}

.child-branch:only-child::before,
.child-branch:only-child::after {
  display: none;
}

.tree-line-to-child {
  position: absolute;
  top: 0;
  width: 2px;
  height: 24px;
  background-color: #94a3b8;
}
</style>
<!-- coded by: Hita Pradipta Heroestyo -->
