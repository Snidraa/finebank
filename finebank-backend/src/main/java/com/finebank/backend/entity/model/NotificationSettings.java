package com.finebank.backend.entity.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class NotificationSettings {
	private boolean budgetAlerts = true;
	private boolean billReminders = true;
	private boolean goalUpdates = true;
}
