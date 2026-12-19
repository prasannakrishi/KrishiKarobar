import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/signup_controller.dart';

class SignupView extends GetView<SignupController> {
  const SignupView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/AppBackground.jpeg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Content
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // Logo
                  Center(
                    child: Image.asset(
                      'assets/logos/KrishiKarobar logo.png',
                      height: 100,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Step Indicator
                  Obx(() => _buildStepIndicator()),
                  const SizedBox(height: 20),
                  // Glassmorphic Container
                  ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                          ),
                        ),
                        child: Obx(() {
                          switch (controller.step) {
                            case 1:
                              return _buildPersonalStep();
                            case 2:
                              return _buildOrganizationStep();
                            case 3:
                              return _buildSummaryStep();
                            default:
                              return const SizedBox.shrink();
                          }
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          // Back Button
          Positioned(
            top: 40,
            left: 10,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => controller.previousStep(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _stepCircle(1, 'Personal'),
        _stepLine(1),
        _stepCircle(2, 'Org'),
        _stepLine(2),
        _stepCircle(3, 'Summary'),
      ],
    );
  }

  Widget _stepCircle(int step, String label) {
    bool isActive = controller.step >= step;
    return Column(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? Colors.green : Colors.white.withOpacity(0.3),
            border: Border.all(color: Colors.white.withOpacity(0.5)),
          ),
          child: Center(
            child: Text(
              step.toString(),
              style: TextStyle(
                color: isActive ? Colors.white : Colors.white70,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white60,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _stepLine(int step) {
    bool isActive = controller.step > step;
    return Container(
      width: 40,
      height: 2,
      margin: const EdgeInsets.only(bottom: 16),
      color: isActive ? Colors.green : Colors.white.withOpacity(0.3),
    );
  }

  Widget _buildPersonalStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Personal Details',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        _buildTextField(
          controller: controller.fullNameController,
          hint: 'Full Name',
          icon: Icons.person_outline,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: controller.mobileNumberController,
          hint: 'Mobile Number',
          icon: Icons.phone_android_outlined,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: controller.pinController,
          hint: 'Create PIN',
          icon: Icons.lock_outline,
          isPassword: true,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: controller.confirmPinController,
          hint: 'Confirm PIN',
          icon: Icons.lock_reset_outlined,
          isPassword: true,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 24),
        _buildErrorMessage(),
        _buildActionButton('Next', () => controller.nextStep()),
      ],
    );
  }

  Widget _buildOrganizationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Organization Setup',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        _buildTextField(
          controller: controller.organizationNameController,
          hint: 'Organization Name',
          icon: Icons.business_outlined,
        ),
        const SizedBox(height: 16),
        _buildDropdown(
          label: 'Organization Type',
          value: controller.selectedOrgType,
          items: controller.orgTypes,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: controller.registrationNumberController,
          hint: 'Reg./PAN No.',
          icon: Icons.app_registration_outlined,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: controller.addressController,
          hint: 'Address',
          icon: Icons.location_on_outlined,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: _buildTextField(
                controller: controller.landAreaController,
                hint: 'Land Area',
                icon: Icons.landscape_outlined,
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildDropdown(
                label: 'Unit',
                value: controller.selectedLandUnit,
                items: controller.landUnits,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Farm Type (Select multiple)',
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 8),
        Obx(() => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: controller.farmTypesList.map((type) {
                bool isSelected = controller.selectedFarmTypes.contains(type);
                return GestureDetector(
                  onTap: () => controller.toggleFarmType(type),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.green.withOpacity(0.5)
                          : Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? Colors.green : Colors.white24,
                      ),
                    ),
                    child: Text(
                      type,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              }).toList(),
            )),
        const SizedBox(height: 24),
        _buildErrorMessage(),
        _buildActionButton('Next', () => controller.nextStep()),
      ],
    );
  }

  Widget _buildSummaryStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Account Summary',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        _summaryItem('Full Name', controller.fullNameController.text),
        _summaryItem('Mobile', controller.mobileNumberController.text),
        _summaryItem('Organization', controller.organizationNameController.text),
        _summaryItem('Type', controller.selectedOrgType.value),
        _summaryItem('Address', controller.addressController.text),
        _summaryItem(
            'Area',
            '${controller.landAreaController.text} ${controller.selectedLandUnit.value}'),
        _summaryItem(
            'Farm Types', controller.selectedFarmTypes.join(', ')),
        const SizedBox(height: 32),
        _buildErrorMessage(),
        _buildActionButton(
          'Create Account',
          () => controller.createAccount(),
          isLoading: controller.isCreating,
        ),
      ],
    );
  }

  Widget _summaryItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'N/A' : value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
          prefixIcon: Icon(icon, color: Colors.white70),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required RxString value,
    required List<String> items,
  }) {
    return Obx(() => Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value.value,
              dropdownColor: Colors.grey[900],
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
              isExpanded: true,
              style: const TextStyle(color: Colors.white),
              onChanged: (newValue) {
                if (newValue != null) value.value = newValue;
              },
              items: items.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ),
        ));
  }

  Widget _buildActionButton(String label, VoidCallback onPressed,
      {RxBool? isLoading}) {
    return Obx(() => ElevatedButton(
          onPressed: (isLoading?.value ?? false) ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            elevation: 0,
          ),
          child: (isLoading?.value ?? false)
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16, FontWeight.bold),
                ),
        ));
  }

  Widget _buildErrorMessage() {
    return Obx(() => controller.errorMessage.isNotEmpty
        ? Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              controller.errorMessage,
              style: const TextStyle(color: Colors.redAccent, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          )
        : const SizedBox.shrink());
  }
}