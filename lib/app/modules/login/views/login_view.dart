import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/AppBackground.jpeg'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black45,
                  BlendMode.darken,
                ),
              ),
            ),
          ),
          // Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    Image.asset(
                      'assets/logos/KrishiKarobar logo.png',
                      height: 100,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Krishi Karobar',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Smart Agriculture • Better Farming • Better Business',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Glassmorphism Container
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.lock, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Login with PIN',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Enter your mobile number and PIN to login',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          // Mobile Input
                          Obx(() => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                controller: controller.mobileNumberController,
                                keyboardType: TextInputType.phone,
                                onChanged: (value) => controller.setMobileNumber(value),
                                decoration: InputDecoration(
                                  hintText: 'Mobile Number',
                                  prefixIcon: const Icon(Icons.phone),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.5),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  errorText: controller.mobileError.isEmpty
                                      ? null
                                      : controller.mobileError,
                                ),
                              ),
                            ],
                          )),
                          const SizedBox(height: 16),
                          // PIN Input
                          Obx(() => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                controller: controller.pinController,
                                keyboardType: TextInputType.number,
                                obscureText: true,
                                onChanged: (value) => controller.setPin(value),
                                decoration: InputDecoration(
                                  hintText: 'PIN',
                                  prefixIcon: const Icon(Icons.lock),
                                  suffixIcon: const Icon(Icons.visibility_off),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.5),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  errorText: controller.pinError.isEmpty
                                      ? null
                                      : controller.pinError,
                                ),
                              ),
                            ],
                          )),
                          const SizedBox(height: 24),
                          // Login Button
                          Obx(() => Column(
                            children: [
                              ElevatedButton(
                                onPressed: controller.isLoggingIn
                                    ? null
                                    : () => controller.login(),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (controller.isLoggingIn)
                                      const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    if (controller.isLoggingIn)
                                      const SizedBox(width: 8),
                                    if (!controller.isLoggingIn)
                                      const SizedBox(width: 8),
                                    const Text(
                                      'Login',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                    if (!controller.isLoggingIn)
                                      const SizedBox(width: 8),
                                    if (!controller.isLoggingIn)
                                      const Icon(
                                        Icons.arrow_forward,
                                        color: Colors.white,
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (controller.errorMessage.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8.0),
                                  child: Text(
                                    controller.errorMessage,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 14,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                            ],
                          )),
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TextButton.icon(
                                onPressed: controller.navigateToSignup,
                                icon: const Icon(Icons.person_add),
                                label: const Text('Signup'),
                              ),
                              TextButton(
                                onPressed: () {},
                                child: const Text('Forgot PIN?'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}