package com.finebank.backend.entity;

import java.math.BigDecimal;
import java.time.LocalDate;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.validation.constraints.Positive;

import com.finebank.backend.entity.enums.BillStatus;
import com.finebank.backend.entity.enums.RecurrenceType;

import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.experimental.SuperBuilder;

@Entity
@Table(name = "bills")
@Getter
@Setter
@SuperBuilder
@NoArgsConstructor
@AllArgsConstructor
public class Bill extends BaseEntity {
	@Column(nullable = false)
	private String name;

	private String description;
	@Column(nullable = false)
	@Positive
	private BigDecimal amount;

	@Enumerated(EnumType.STRING)
	@JdbcTypeCode(SqlTypes.NAMED_ENUM)
	@Column(nullable = false)
	@Builder.Default
	private BillStatus status = BillStatus.PENDING;

	private LocalDate nextDueDate;

	private LocalDate lastPaidDate;

	@Enumerated(EnumType.STRING)
	@JdbcTypeCode(SqlTypes.NAMED_ENUM)
	@Column(name = "recurrence_type", nullable = false)
	@Builder.Default
	private RecurrenceType recurrenceType = RecurrenceType.NONE;

	@Positive
	private Integer recurrenceInterval;

	@Column(name = "is_active", nullable = false)
	@Builder.Default
	private boolean isActive = true;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "space_id", nullable = false, updatable = false)
	private Space space;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "category_id", nullable = false, updatable = false)
	private Category category;
}
