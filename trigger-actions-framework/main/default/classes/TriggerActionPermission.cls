/*
   Copyright 2026 Google LLC

   Licensed under the Apache License, Version 2.0 (the "License");
   you may not use this file except in compliance with the License.
   You may obtain a copy of the License at

	https://www.apache.org/licenses/LICENSE-2.0

   Unless required by applicable law or agreed to in writing, software
   distributed under the License is distributed on an "AS IS" BASIS,
   WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
   See the License for the specific language governing permissions and
   limitations under the License.
 */

/**
 * @description Evaluates the `Bypass_Permission__c` and `Required_Permission__c` pairs defined on
 * Trigger Action, sObject Trigger Setting, and DML Finalizer custom metadata.
 *
 * Results of `FeatureManagement.checkPermission` are cached for the rest of the transaction.
 */
public inherited sharing class TriggerActionPermission {
	@TestVisible
	private static Map<String, Boolean> userHasPermission = new Map<String, Boolean>();

	/**
	 * @description Check if execution is bypassed by a pair of permissions.
	 *
	 * @param bypassPermission The permission which bypasses execution when the user has it (optional).
	 * @param requiredPermission The permission which bypasses execution when the user lacks it (optional).
	 * @return True if the user has the bypass permission or lacks the required permission.
	 */
	public static Boolean isBypassed(
		String bypassPermission,
		String requiredPermission
	) {
		return (bypassPermission != null && hasPermission(bypassPermission)) ||
			(requiredPermission != null && !hasPermission(requiredPermission));
	}

	private static Boolean hasPermission(String permissionName) {
		Boolean result = userHasPermission.get(permissionName);
		if (result == null) {
			result = FeatureManagement.checkPermission(permissionName);
			userHasPermission.put(permissionName, result);
		}
		return result;
	}
}
