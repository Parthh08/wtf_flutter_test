import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';

final authStateProvider = StateProvider<User?>((ref) => null);

class AuthService {
  final Ref ref;
  
  AuthService(this.ref);

  void loginAsMember() {
    ref.read(authStateProvider.notifier).state = User(
      id: 'u_dk', 
      role: 'member', 
      name: 'DK', 
      email: 'dk@example.com', 
      assignedTrainerId: 'u_aarav'
    );
  }

  void loginAsTrainer() {
    ref.read(authStateProvider.notifier).state = User(
      id: 'u_aarav', 
      role: 'trainer', 
      name: 'Aarav (Lead Trainer)', 
      email: 'aarav@example.com'
    );
  }
  
  void logout() {
    ref.read(authStateProvider.notifier).state = null;
  }
}

final authServiceProvider = Provider((ref) => AuthService(ref));
