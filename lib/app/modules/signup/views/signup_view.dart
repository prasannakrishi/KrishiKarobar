import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/signup_controller.dart';

class SignupView extends GetView<SignupController> {
  const SignupView({super.key});

  Widget _buildNumberPad(SignupController ctrl) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNumberButton('1', ctrl),
            _buildNumberButton('2', ctrl),
            _buildNumberButton('3', ctrl),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNumberButton('4', ctrl),
            _buildNumberButton('5', ctrl),
            _buildNumberButton('6', ctrl),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNumberButton('7', ctrl),
            _buildNumberButton('8', ctrl),
            _buildNumberButton('9', ctrl),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const SizedBox(width: 70),
            _buildNumberButton('0', ctrl),
            const SizedBox(width: 70),
          ],
        ),
      ],
    );
  }

  Widget _buildNumberButton(String number, SignupController ctrl) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Obx(() {
        final isActive = ctrl.pinController1.text.isNotEmpty ||
            ctrl.pinController2.text.isNotEmpty ||
            ctrl.pinController3.text.isNotEmpty;

        bool isTargetActive = false;

        switch (ctrl.step) {
          case 1:
            if (ctrl.pinController1.text.isEmpty) {
              isTargetActive = true;
            }
            break;
          case 2:
            if (ctrl.pinController1.text.isNotEmpty &&
                ctrl.pinController2.text.isEmpty) {
              isTargetActive = true;
            }
            break;
          case 3:
            if (ctrl.pinController1.text.isNotEmpty &&
                ctrl.pinController2.text.isNotEmpty &&
                ctrl.pinController3.text.isEmpty) {
              isTargetActive = true;
            }
            break;
          default:
        }

        return GestureDetector(
          onTap: () {
            if (ctrl.step == 1) {
              ctrl.pinController1.text += number;
              if (ctrl.pinController1.text.length == 1) {
                ctrl.step = 2;
              }
            } else if (ctrl.step == 2) {
              ctrl.pinController2.text += number;
              if (ctrl.pinController2.text.length == 1) {
                ctrl.step = 3;
              }
            } else {
              ctrl.pinController3.text += number;
              ctrl.createAccount();
            }
          },
          child: CircleAvatar(
            radius: 28,
            backgroundColor: isActive || isTargetActive
                ? Theme.of(Get.context!).primaryColor
                : Colors.grey[300],
            child: Text(
              number,
              style: TextStyle(
                fontSize: 24,
                color: isActive || isTargetActive ? Colors.white : Colors.black,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildPinIndicators(SignupController ctrl) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Obx(() => Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ctrl.step >= 1
                    ? Theme.of(Get.context!).primaryColor
                    : Colors.grey[300],
              ),
            )),
        const SizedBox(width: 16),
        Obx(() => Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ctrl.step >= 2
                    ? Theme.of(Get.context!).primaryColor
                    : Colors.grey[300],
              ),
            )),
        const SizedBox(width: 16),
        Obx(() => Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ctrl.step >= 3
                    ? Theme.of(Get.context!).primaryColor
                    : Colors.grey[300],
              ),
            )),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<SignupController>();

    return Scaffold(
      appBar: AppBar(
        title: Text('signup'.tr),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Obx(() {
            if (ctrl.step == 1) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'create_account'.tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'account_type'.tr,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Obx(() => FilterChip(
                        selected:
                            ctrl.accountType == AccountType.individual,
                        onSelected: (selected) {
                          ctrl.setAccountType(AccountType.individual.name);
                        },
                        label: Text('individual'.tr),
                      )),
                      const SizedBox(width: 16),
                      Obx(() => FilterChip(
                        selected:
                            ctrl.accountType == AccountType.organization,
                        onSelected: (selected) {
                          ctrl.setAccountType(AccountType.organization.name);
                        },
                        label: Text('organization'.tr),
                      )),
                    ],
                  ),
                ],
              );
            } else if (ctrl.step == 2) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'organization_name_title'.tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: ctrl.organizationNameController,
                    decoration: InputDecoration(
                      hintText: 'organization_name_hint'.tr,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: ctrl.setOrganizationName,
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: ctrl.previousStep,
                    child: Text('back'.tr),
                  ),
                ],
              );
            } else {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'create_pin'.tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPinIndicators(ctrl),
                  const SizedBox(height: 16),
                  Obx(() => ctrl.errorMessage.isNotEmpty
                      ? Text(
                          ctrl.errorMessage,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        )
                      : const SizedBox.shrink()),
                  const SizedBox(height: 32),
                  _buildNumberPad(ctrl),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      ctrl.resetForm();
                    },
                    child: Text('clear_all'.tr),
                  ),
                ],
              );
            }
          }),
        ),
      ),
    );
  }
}