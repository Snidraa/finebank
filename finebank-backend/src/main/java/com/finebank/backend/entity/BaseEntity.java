package com.finebank.backend.entity;

import java.time.OffsetDateTime;
import java.util.Objects;
import java.util.UUID;

import jakarta.persistence.Column;
import jakarta.persistence.EntityListeners;
import jakarta.persistence.Id;
import jakarta.persistence.MappedSuperclass;
import jakarta.persistence.Version;

import com.github.f4b6a3.uuid.UuidCreator;

import org.hibernate.Hibernate;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.annotation.LastModifiedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.experimental.SuperBuilder;

@Getter
@Setter
@SuperBuilder
@NoArgsConstructor
@AllArgsConstructor
@MappedSuperclass
@EntityListeners(AuditingEntityListener.class)
public abstract class BaseEntity {

	@Id
	@Column(name = "id", updatable = false, nullable = false)
	@Builder.Default
	private UUID id = UuidCreator.getTimeOrderedEpoch();

	@CreatedDate
	@Column(name = "created_at", updatable = false, nullable = false)
	@Builder.Default
	private OffsetDateTime createdAt = OffsetDateTime.now();

	@LastModifiedDate
	@Column(name = "updated_at", nullable = false)
	@Builder.Default
	private OffsetDateTime updatedAt = OffsetDateTime.now();

	@Version
	@Column(name = "version", nullable = false)
	@Builder.Default
	private Integer version = 0;

	@Column(name = "is_deleted", nullable = false)
	@Builder.Default
	private boolean isDeleted = false;

	@Override
	public final boolean equals(Object o) {
		if (this == o)
			return true;
		if (o == null)
			return false;

		Class<?> oEffectiveClass = Hibernate.getClass(o);
		Class<?> thisEffectiveClass = Hibernate.getClass(this);

		if (thisEffectiveClass != oEffectiveClass)
			return false;

		BaseEntity that = (BaseEntity) o;
		return id != null && Objects.equals(id, that.id);
	}

	@Override
	public final int hashCode() {
		return Hibernate.getClass(this).hashCode();
	}
}
