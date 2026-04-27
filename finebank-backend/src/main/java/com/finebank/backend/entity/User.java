package com.finebank.backend.entity;

import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;

import com.finebank.backend.entity.enums.AppTheme;
import com.finebank.backend.entity.enums.UserRole;
import com.finebank.backend.entity.model.NotificationSettings;

import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.experimental.SuperBuilder;

@Entity
@Table(name = "users")
@Getter
@Setter
@SuperBuilder
@NoArgsConstructor
@AllArgsConstructor
public class User extends BaseEntity {

	@Column(unique = true, nullable = false)
	private String email;

	@Column(name = "password_hash", nullable = false)
	private String passwordHash;

	@Enumerated(EnumType.STRING)
	@JdbcTypeCode(SqlTypes.NAMED_ENUM)
	@Column(name = "role", nullable = false)
	@Builder.Default
	private UserRole role = UserRole.USER;

	private String name;

	@Column(name = "avatar_url")
	private String avatarUrl;

	@Builder.Default
	private String lang = "ru";

	@Builder.Default
	private String timezone = "UTC";

	@Column(length = 3, nullable = false, columnDefinition = "char(3)")
	@Builder.Default
	private String currency = "KZT";

	@Enumerated(EnumType.STRING)
	@JdbcTypeCode(SqlTypes.NAMED_ENUM)
	@Column(name = "app_theme", nullable = false)
	@Builder.Default
	private AppTheme theme = AppTheme.SYSTEM;

	@Column(name = "notifications_enabled", nullable = false)
	@Builder.Default
	private boolean notificationsEnabled = true;

	@JdbcTypeCode(SqlTypes.JSON)
	@Column(name = "notification_settings", columnDefinition = "jsonb")
	@Builder.Default
	private NotificationSettings notificationSettings = new NotificationSettings();

	@Column(name = "is_verified", nullable = false)
	private boolean isVerified;

	@Column(name = "email_verified_at")
	private OffsetDateTime emailVerifiedAt;

	@Column(name = "verification_token")
	private String verificationToken;

	@Column(name = "verification_token_expiry")
	private OffsetDateTime verificationTokenExpiry;

	@Column(name = "reset_password_token")
	private String resetPasswordToken;

	@Column(name = "reset_password_token_expiry")
	private OffsetDateTime resetPasswordTokenExpiry;

	@OneToMany(mappedBy = "user", fetch = FetchType.LAZY)
	@Builder.Default
	private List<Account> accounts = new ArrayList<>();

	@OneToMany(mappedBy = "user", fetch = FetchType.LAZY)
	@Builder.Default
	private List<Category> categories = new ArrayList<>();
	//
	// @OneToMany(mappedBy = "user", fetch = FetchType.LAZY)
	// @Builder.Default
	// private List<Notification> notifications = new ArrayList<>();
}
