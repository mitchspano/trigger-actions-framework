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
 * Each field holds a comma-separated list of custom permission API names. Whitespace around
 * the names is ignored, so `Perm_A,Perm_B` and `Perm_A, Perm_B` mean the same thing.
 *
 * Results of `FeatureManagement.checkPermission` are cached for the rest of the transaction.
 */
public inherited sharing class TriggerActionPermission {
	private static final String COMMA = ',';

	@TestVisible
	private static Map<String, Boolean> userHasPermission = new Map<String, Boolean>();

	/**
	 * @description Check if execution is bypassed by a pair of permission lists.
	 *
	 * Execution is bypassed when the running user has any one of the bypass permissions,
	 * or when required permissions are defined and the running user has none of them.
	 *
	 * @param bypassPermissions A comma-separated list of permissions which bypass execution when the user has any one of them (optional).
	 * @param requiredPermissions A comma-separated list of permissions of which the user needs at least one to avoid a bypass (optional).
	 * @return True if the user has any bypass permission, or if required permissions are defined and the user has none of them.
	 */
	public static Boolean isBypassed(
		String bypassPermissions,
		String requiredPermissions
	) {
		List<String> required = splitPermissions(requiredPermissions);
		return hasAnyPermission(splitPermissions(bypassPermissions)) ||
			(!required.isEmpty() && !hasAnyPermission(required));
	}

	/**
	 * @description Split a comma-separated list of permission names into non-blank names.
	 * All whitespace is removed first, so names may be separated by a comma or a comma and a space.
	 *
	 * @param permissionNames A comma-separated list of custom permission API names.
	 * @return The individual permission names. Empty when the input is blank.
	 */
	private static List<String> splitPermissions(String permissionNames) {
		List<String> result = new List<String>();
		if (String.isBlank(permissionNames)) {
			return result;
		}
		for (
			String permissionName : permissionNames.deleteWhitespace().split(COMMA)
		) {
			if (String.isNotBlank(permissionName)) {
				result.add(permissionName);
			}
		}
		return result;
	}

	/**
	 * @description Check if the running user has any one of the permissions. Stops at the first match.
	 *
	 * @param permissionNames The custom permission API names to check.
	 * @return True if the user has at least one of the permissions, false otherwise.
	 */
	private static Boolean hasAnyPermission(List<String> permissionNames) {
		for (String permissionName : permissionNames) {
			if (hasPermission(permissionName)) {
				return true;
			}
		}
		return false;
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
