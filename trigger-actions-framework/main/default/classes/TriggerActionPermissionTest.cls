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
@IsTest(isParallel=true)
@SuppressWarnings('PMD.ApexDoc,PMD.ApexUnitTestClassShouldHaveRunAs')
private with sharing class TriggerActionPermissionTest {
	private static final String BYPASS_PERMISSION = 'Bogus_Bypass_Permission';
	private static final String REQUIRED_PERMISSION = 'Bogus_Required_Permission';
	private static final String BYPASS_PERMISSION_2 = 'Bogus_Bypass_Permission_2';
	private static final String REQUIRED_PERMISSION_2 = 'Bogus_Required_Permission_2';
	private static final String BYPASS_PERMISSION_LIST =
		BYPASS_PERMISSION +
		', ' +
		BYPASS_PERMISSION_2;
	private static final String REQUIRED_PERMISSION_LIST =
		REQUIRED_PERMISSION +
		' , ' +
		REQUIRED_PERMISSION_2;
	private static final String SHOULD_BE_BYPASSED = 'Execution should be bypassed';
	private static final String SHOULD_NOT_BE_BYPASSED = 'Execution should not be bypassed';

	@IsTest
	private static void noPermissionsShouldNotBeBypassed() {
		System.Assert.isFalse(
			TriggerActionPermission.isBypassed(null, null),
			SHOULD_NOT_BE_BYPASSED
		);
		System.Assert.isTrue(
			TriggerActionPermission.userHasPermission.isEmpty(),
			'No permissions should be checked when none are defined'
		);
	}

	@IsTest
	private static void userWithBypassPermissionShouldBeBypassed() {
		TriggerActionPermission.userHasPermission.put(BYPASS_PERMISSION, true);

		System.Assert.isTrue(
			TriggerActionPermission.isBypassed(BYPASS_PERMISSION, null),
			SHOULD_BE_BYPASSED
		);
	}

	@IsTest
	private static void userWithoutBypassPermissionShouldNotBeBypassed() {
		TriggerActionPermission.userHasPermission.put(BYPASS_PERMISSION, false);

		System.Assert.isFalse(
			TriggerActionPermission.isBypassed(BYPASS_PERMISSION, null),
			SHOULD_NOT_BE_BYPASSED
		);
	}

	@IsTest
	private static void userWithRequiredPermissionShouldNotBeBypassed() {
		TriggerActionPermission.userHasPermission.put(REQUIRED_PERMISSION, true);

		System.Assert.isFalse(
			TriggerActionPermission.isBypassed(null, REQUIRED_PERMISSION),
			SHOULD_NOT_BE_BYPASSED
		);
	}

	@IsTest
	private static void userWithoutRequiredPermissionShouldBeBypassed() {
		TriggerActionPermission.userHasPermission.put(REQUIRED_PERMISSION, false);

		System.Assert.isTrue(
			TriggerActionPermission.isBypassed(null, REQUIRED_PERMISSION),
			SHOULD_BE_BYPASSED
		);
	}

	@IsTest
	private static void bypassPermissionShouldTakePrecedenceOverRequiredPermission() {
		TriggerActionPermission.userHasPermission.put(BYPASS_PERMISSION, true);
		TriggerActionPermission.userHasPermission.put(REQUIRED_PERMISSION, true);

		System.Assert.isTrue(
			TriggerActionPermission.isBypassed(
				BYPASS_PERMISSION,
				REQUIRED_PERMISSION
			),
			SHOULD_BE_BYPASSED
		);
	}

	@IsTest
	private static void userWithRequiredAndWithoutBypassPermissionShouldNotBeBypassed() {
		TriggerActionPermission.userHasPermission.put(BYPASS_PERMISSION, false);
		TriggerActionPermission.userHasPermission.put(REQUIRED_PERMISSION, true);

		System.Assert.isFalse(
			TriggerActionPermission.isBypassed(
				BYPASS_PERMISSION,
				REQUIRED_PERMISSION
			),
			SHOULD_NOT_BE_BYPASSED
		);
	}

	@IsTest
	private static void uncheckedPermissionShouldBeCheckedAndCached() {
		Boolean isBypassed = TriggerActionPermission.isBypassed(
			BYPASS_PERMISSION,
			null
		);

		System.Assert.isFalse(isBypassed, SHOULD_NOT_BE_BYPASSED);
		System.Assert.areEqual(
			false,
			TriggerActionPermission.userHasPermission.get(BYPASS_PERMISSION),
			'The result of the permission check should be cached'
		);
	}

	@IsTest
	private static void requiredPermissionShouldNotBeCheckedWhenAlreadyBypassed() {
		TriggerActionPermission.userHasPermission.put(BYPASS_PERMISSION, true);

		TriggerActionPermission.isBypassed(BYPASS_PERMISSION, REQUIRED_PERMISSION);

		System.Assert.isFalse(
			TriggerActionPermission.userHasPermission.containsKey(
				REQUIRED_PERMISSION
			),
			'The required permission should not be checked once the bypass permission applies'
		);
	}

	@IsTest
	private static void blankPermissionListsShouldNotBeBypassed() {
		System.Assert.isFalse(
			TriggerActionPermission.isBypassed('', ' '),
			SHOULD_NOT_BE_BYPASSED
		);
		System.Assert.isFalse(
			TriggerActionPermission.isBypassed(' , ,', ',,'),
			'A list with no permission names should be treated as undefined'
		);
		System.Assert.isTrue(
			TriggerActionPermission.userHasPermission.isEmpty(),
			'No permissions should be checked when the lists hold no names'
		);
	}

	@IsTest
	private static void userWithAnyBypassPermissionInListShouldBeBypassed() {
		TriggerActionPermission.userHasPermission.put(BYPASS_PERMISSION, false);
		TriggerActionPermission.userHasPermission.put(BYPASS_PERMISSION_2, true);

		System.Assert.isTrue(
			TriggerActionPermission.isBypassed(BYPASS_PERMISSION_LIST, null),
			SHOULD_BE_BYPASSED
		);
	}

	@IsTest
	private static void userWithNoBypassPermissionInListShouldNotBeBypassed() {
		TriggerActionPermission.userHasPermission.put(BYPASS_PERMISSION, false);
		TriggerActionPermission.userHasPermission.put(BYPASS_PERMISSION_2, false);

		System.Assert.isFalse(
			TriggerActionPermission.isBypassed(BYPASS_PERMISSION_LIST, null),
			SHOULD_NOT_BE_BYPASSED
		);
	}

	@IsTest
	private static void userWithAnyRequiredPermissionInListShouldNotBeBypassed() {
		TriggerActionPermission.userHasPermission.put(REQUIRED_PERMISSION, false);
		TriggerActionPermission.userHasPermission.put(REQUIRED_PERMISSION_2, true);

		System.Assert.isFalse(
			TriggerActionPermission.isBypassed(null, REQUIRED_PERMISSION_LIST),
			SHOULD_NOT_BE_BYPASSED
		);
	}

	@IsTest
	private static void userWithNoRequiredPermissionInListShouldBeBypassed() {
		TriggerActionPermission.userHasPermission.put(REQUIRED_PERMISSION, false);
		TriggerActionPermission.userHasPermission.put(REQUIRED_PERMISSION_2, false);

		System.Assert.isTrue(
			TriggerActionPermission.isBypassed(null, REQUIRED_PERMISSION_LIST),
			SHOULD_BE_BYPASSED
		);
	}

	@IsTest
	private static void eachPermissionInListShouldBeCheckedOnceWithoutSurroundingSpaces() {
		TriggerActionPermission.isBypassed(
			BYPASS_PERMISSION_LIST,
			REQUIRED_PERMISSION_LIST
		);

		System.Assert.areEqual(
			new Set<String>{
				BYPASS_PERMISSION,
				BYPASS_PERMISSION_2,
				REQUIRED_PERMISSION,
				REQUIRED_PERMISSION_2
			},
			TriggerActionPermission.userHasPermission.keySet(),
			'Each permission in the lists should be checked and cached, without surrounding spaces'
		);
	}

	@IsTest
	private static void permissionsAfterTheFirstMatchShouldNotBeChecked() {
		TriggerActionPermission.userHasPermission.put(BYPASS_PERMISSION, true);

		TriggerActionPermission.isBypassed(BYPASS_PERMISSION_LIST, null);

		System.Assert.isFalse(
			TriggerActionPermission.userHasPermission.containsKey(
				BYPASS_PERMISSION_2
			),
			'The search should stop at the first permission the user has'
		);
	}
}
