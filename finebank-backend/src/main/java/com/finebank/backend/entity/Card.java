package com.finebank.backend.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.experimental.SuperBuilder;

@Entity
@Table(name = "cards")
@Getter
@Setter
@SuperBuilder
@NoArgsConstructor
@AllArgsConstructor
public class Card extends BaseEntity {
	@Column(nullable = false)
	private String name;

	private String provider;

	@Column(name = "last_four_digits")
	@Size(min = 4, max = 4)
	@Pattern(regexp = "^\\d{4}$", message = "Должно быть ровно 4 цифры")
	private String lastFourDigits;

	private String description;

	@Column(nullable = false)
	@Builder.Default
	private boolean isActive = true;

	@ManyToOne(fetch = FetchType.LAZY)
	@JoinColumn(name = "account_id", nullable = false, updatable = false)
	private Account account;
}
