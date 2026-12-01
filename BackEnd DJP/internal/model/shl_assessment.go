package model

import "time"

// ShlAssessment represents the shl_assessment table
type ShlAssessment struct {
	ID             int       `gorm:"primaryKey;column:id;autoIncrement" json:"id"`
	Tahun          int       `gorm:"column:tahun" json:"tahun"`
	Tanggal        time.Time `gorm:"column:tanggal" json:"tanggal"`
	NamaPegawai    string    `gorm:"column:nama_pegawai" json:"nama_pegawai"`
	NIP            string    `gorm:"column:nip" json:"nip"`
	PeopleReportID *int      `gorm:"column:people_report_id" json:"people_report_id"`

	// OPQ Personality (Work Styles & Behavior)
	OpqPersuasive            *int `gorm:"column:opq_persuasive" json:"opq_persuasive"`
	OpqControlling           *int `gorm:"column:opq_controlling" json:"opq_controlling"`
	OpqOutspoken             *int `gorm:"column:opq_outspoken" json:"opq_outspoken"`
	OpqIndependentMinded     *int `gorm:"column:opq_independent_minded" json:"opq_independent_minded"`
	OpqOutgoing              *int `gorm:"column:opq_outgoing" json:"opq_outgoing"`
	OpqAffiliative           *int `gorm:"column:opq_affiliative" json:"opq_affiliative"`
	OpqSociallyConfident     *int `gorm:"column:opq_socially_confident" json:"opq_socially_confident"`
	OpqModest                *int `gorm:"column:opq_modest" json:"opq_modest"`
	OpqDemocratic            *int `gorm:"column:opq_democratic" json:"opq_democratic"`
	OpqCaring                *int `gorm:"column:opq_caring" json:"opq_caring"`
	OpqDataRational          *int `gorm:"column:opq_data_rational" json:"opq_data_rational"`
	OpqEvaluative            *int `gorm:"column:opq_evaluative" json:"opq_evaluative"`
	OpqBehavioural           *int `gorm:"column:opq_behavioural" json:"opq_behavioural"`
	OpqConventional          *int `gorm:"column:opq_conventional" json:"opq_conventional"`
	OpqConceptual            *int `gorm:"column:opq_conceptual" json:"opq_conceptual"`
	OpqInnovative            *int `gorm:"column:opq_innovative" json:"opq_innovative"`
	OpqVarietySeeking        *int `gorm:"column:opq_variety_seeking" json:"opq_variety_seeking"`
	OpqAdaptable             *int `gorm:"column:opq_adaptable" json:"opq_adaptable"`
	OpqForwardThinking       *int `gorm:"column:opq_forward_thinking" json:"opq_forward_thinking"`
	OpqDetailConscious       *int `gorm:"column:opq_detail_conscious" json:"opq_detail_conscious"`
	OpqConscientious         *int `gorm:"column:opq_conscientious" json:"opq_conscientious"`
	OpqRuleFollowing         *int `gorm:"column:opq_rule_following" json:"opq_rule_following"`
	OpqRelaxed               *int `gorm:"column:opq_relaxed" json:"opq_relaxed"`
	OpqWorrying              *int `gorm:"column:opq_worrying" json:"opq_worrying"`
	OpqToughMinded           *int `gorm:"column:opq_tough_minded" json:"opq_tough_minded"`
	OpqOptimistic            *int `gorm:"column:opq_optimistic" json:"opq_optimistic"`
	OpqTrusting              *int `gorm:"column:opq_trusting" json:"opq_trusting"`
	OpqEmotionallyControlled *int `gorm:"column:opq_emotionally_controlled" json:"opq_emotionally_controlled"`
	OpqVigorous              *int `gorm:"column:opq_vigorous" json:"opq_vigorous"`
	OpqCompetitive           *int `gorm:"column:opq_competitive" json:"opq_competitive"`
	OpqAchieving             *int `gorm:"column:opq_achieving" json:"opq_achieving"`
	OpqDecisive              *int `gorm:"column:opq_decisive" json:"opq_decisive"`
	OpqConsistency           *int `gorm:"column:opq_consistency" json:"opq_consistency"`

	// Kompetensi Perilaku Model Lama
	OrientasiPelangganRating           *int `gorm:"column:orientasi_pelanggan_rating" json:"orientasi_pelanggan_rating"`
	OrientasiPelangganStandar          *int `gorm:"column:orientasi_pelanggan_standar" json:"orientasi_pelanggan_standar"`
	KepemimpinanRating                 *int `gorm:"column:kepemimpinan_rating" json:"kepemimpinan_rating"`
	KepemimpinanStandar                *int `gorm:"column:kepemimpinan_standar" json:"kepemimpinan_standar"`
	PenyelesaianMasalahKreatifRating   *int `gorm:"column:penyelesaian_masalah_secara_kreatif_rating" json:"penyelesaian_masalah_secara_kreatif_rating"`
	PenyelesaianMasalahKreatifStandar  *int `gorm:"column:penyelesaian_masalah_secara_kreatif_standar" json:"penyelesaian_masalah_secara_kreatif_standar"`
	KolaborasiRating                   *int `gorm:"column:kolaborasi_rating" json:"kolaborasi_rating"`
	KolaborasiStandar                  *int `gorm:"column:kolaborasi_standar" json:"kolaborasi_standar"`
	LiterasiDigitalRating              *int `gorm:"column:literasi_digital_rating" json:"literasi_digital_rating"`
	LiterasiDigitalStandar             *int `gorm:"column:literasi_digital_standar" json:"literasi_digital_standar"`

	// Kompetensi Perilaku Model Baru
	IntegrityRating                       *int `gorm:"column:integrity_rating" json:"integrity_rating"`
	IntegrityStandar                      *int `gorm:"column:integrity_standar" json:"integrity_standar"`
	AchievementOrientationRating          *int `gorm:"column:achievement_orientation_rating" json:"achievement_orientation_rating"`
	AchievementOrientationStandar         *int `gorm:"column:achievement_orientation_standar" json:"achievement_orientation_standar"`
	CustomerFocusRating                   *int `gorm:"column:customer_focus_rating" json:"customer_focus_rating"`
	CustomerFocusStandar                  *int `gorm:"column:customer_focus_standar" json:"customer_focus_standar"`
	DigitalLiteracyRating                 *int `gorm:"column:digital_literacy_rating" json:"digital_literacy_rating"`
	DigitalLiteracyStandar                *int `gorm:"column:digital_literacy_standar" json:"digital_literacy_standar"`
	InnovationRating                      *int `gorm:"column:innovation_rating" json:"innovation_rating"`
	InnovationStandar                     *int `gorm:"column:innovation_standar" json:"innovation_standar"`
	TeamworkRating                        *int `gorm:"column:teamwork_rating" json:"teamwork_rating"`
	TeamworkStandar                       *int `gorm:"column:teamwork_standar" json:"teamwork_standar"`
	BuildingStrategicPartnershipRating    *int `gorm:"column:building_strategic_partnership_rating" json:"building_strategic_partnership_rating"`
	BuildingStrategicPartnershipStandar   *int `gorm:"column:building_strategic_partnership_standar" json:"building_strategic_partnership_standar"`
	GlobalBusinessSavvyRating             *int `gorm:"column:global_business_savvy_rating" json:"global_business_savvy_rating"`
	GlobalBusinessSavvyStandar            *int `gorm:"column:global_business_savvy_standar" json:"global_business_savvy_standar"`
	LeadershipRating                      *int `gorm:"column:leadership_rating" json:"leadership_rating"`
	LeadershipStandar                     *int `gorm:"column:leadership_standar" json:"leadership_standar"`
	ManagingWorkRating                    *int `gorm:"column:managing_work_rating" json:"managing_work_rating"`
	ManagingWorkStandar                   *int `gorm:"column:managing_work_standar" json:"managing_work_standar"`
	ProblemSolvingDecisionMakingRating    *int `gorm:"column:problem_solving_decision_making_rating" json:"problem_solving_decision_making_rating"`
	ProblemSolvingDecisionMakingStandar   *int `gorm:"column:problem_solving_decision_making_standar" json:"problem_solving_decision_making_standar"`

	// Kemampuan Kognitif / Ability Test
	KemampuanVerbalRawScore      *int `gorm:"column:kemampuan_verbal_raw_score" json:"kemampuan_verbal_raw_score"`
	KemampuanVerbalAkurasi       *int `gorm:"column:kemampuan_verbal_akurasi" json:"kemampuan_verbal_akurasi"`
	KemampuanVerbalPercentile    *int `gorm:"column:kemampuan_verbal_percentile" json:"kemampuan_verbal_percentile"`
	KemampuanNumerikalRawScore   *int `gorm:"column:kemampuan_numerikal_raw_score" json:"kemampuan_numerikal_raw_score"`
	KemampuanNumerikalAkurasi    *int `gorm:"column:kemampuan_numerikal_akurasi" json:"kemampuan_numerikal_akurasi"`
	KemampuanNumerikalPercentile *int `gorm:"column:kemampuan_numerikal_percentile" json:"kemampuan_numerikal_percentile"`

	CreatedAt time.Time `gorm:"column:created_at" json:"created_at"`
	UpdatedAt time.Time `gorm:"column:updated_at" json:"updated_at"`
}

func (ShlAssessment) TableName() string {
	return "shl_assessment"
}
// coded by: Hita Pradipta Heroestyo
