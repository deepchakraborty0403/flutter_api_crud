import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;

import 'core/constants/app_constants.dart';
import 'data/models/post_model.dart';
import 'data/datasources/post_remote_datasource.dart';
import 'data/datasources/post_local_datasource.dart';
import 'data/repositories/post_repository_impl.dart';
import 'providers/post_provider.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  final postBox = await Hive.openBox<PostModel>(AppConstants.hiveBoxName);
  
  runApp(MyApp(postBox: postBox));
}

class MyApp extends StatelessWidget {
  final Box<PostModel> postBox;

  const MyApp({Key? key, required this.postBox}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final httpClient = http.Client();
    final remoteDataSource = PostRemoteDataSourceImpl(client: httpClient);
    final localDataSource = PostLocalDataSourceImpl(postBox: postBox);
    final repository = PostRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => PostProvider(repository: repository),
        ),
      ],
      child: MaterialApp(
        title: 'Flutter CRUD Demo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/home': (context) => const HomeScreen(),
        },
      ),
    );
  }
}