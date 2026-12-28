import 'package:eco_ushuaia/core/network/http_client.dart';
import 'package:eco_ushuaia/features/auth/domain/repositories/domicilio_repository.dart';
import 'package:eco_ushuaia/features/auth/presentation/viewmodels/domicilio_viewmodel.dart';
import 'package:eco_ushuaia/core/ui/navigation/buttom_nav_bar.dart';
import 'package:eco_ushuaia/features/calendar/domain/repositories/categoria_noticias_repositories.dart';
import 'package:eco_ushuaia/features/calendar/domain/repositories/recordatorio_personal_repository.dart';
import 'package:eco_ushuaia/features/calendar/presentation/calendar_screen.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/categoria_noticias_viewmodel.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/recordatorio_personal_viewmodel.dart';
import 'package:eco_ushuaia/features/home/presentation/home_screen.dart';
import 'package:eco_ushuaia/features/map/domain/repositories/categoria_residuos_repository.dart';
import 'package:eco_ushuaia/features/map/domain/repositories/residuo_repository.dart';
import 'package:eco_ushuaia/features/map/presentation/container_mapa_screen.dart';
import 'package:eco_ushuaia/features/map/presentation/viewmodels/categoria_residuos_viewmodel.dart';
import 'package:eco_ushuaia/features/map/presentation/viewmodels/residuo_viewmodel.dart';
import 'package:eco_ushuaia/features/settings/presentation/settings_screen.dart';
import 'package:eco_ushuaia/features/shell/data/repositories/usuario_repository_imp.dart';
import 'package:eco_ushuaia/features/shell/data/sources/usuarios_remote_data_sources.dart';
import 'package:eco_ushuaia/features/shell/domain/repositories/usuario_repository.dart';
import 'package:eco_ushuaia/features/shell/presentation/navigation/shell_tab_selection_notification.dart';
import 'package:eco_ushuaia/features/shell/presentation/viewmodels/usuario_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ContainerHomeScreen extends StatefulWidget {
  final int initialIndex;

  const ContainerHomeScreen({super.key, this.initialIndex = 0});

  @override
  State<ContainerHomeScreen> createState() => _ContainerHomeScreenState();
}

class _ContainerHomeScreenState extends State<ContainerHomeScreen> {
  late int _selectedIndex;
  late final List<GlobalKey<NavigatorState>> _navigatorKeys;
  late final List<bool> _loadedTabs;
  final List<WidgetBuilder> _pageBuilders = [
    (_) => HomeScreen(),
    (_) => CalenderScreen(),
    (_) => ContainerMapaScreen(),
    (_) => SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _navigatorKeys = List.generate(_pageBuilders.length, (_) => GlobalKey<NavigatorState>());
    _loadedTabs = List.generate(_pageBuilders.length, (index) => index == _selectedIndex);
  }

  bool _shouldResetTabOnSelect(int index) {
    return index == 1 || index == 3;
  }

  void _resetTabToRoot(int index) {
    _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
  }

  void _selectTab(int idx) {
    if (idx == _selectedIndex) {
      if (_shouldResetTabOnSelect(idx)) {
        _resetTabToRoot(idx);
      }
      return;
    }

    setState(() {
      _selectedIndex = idx;
      _loadedTabs[idx] = true;
    });

    if (_shouldResetTabOnSelect(idx)) {
      _resetTabToRoot(idx);
    }
  }

  Widget _buildTabNavigator(int index) {
    if (!_loadedTabs[index]) {
      return const SizedBox.shrink();
    }

    return Navigator(
      key: _navigatorKeys[index],
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
          builder: _pageBuilders[index],
          settings: settings,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ProxyProvider<ApiClient, UsuariosRemoteDataSources>(
          update: (_, api, __) => UsuariosRemoteDataSources(api),
        ),
        ProxyProvider<UsuariosRemoteDataSources, UsuarioRepository>(
          update: (_, ds, __) => UsuarioRepositoryImp(ds),
        ),
        ChangeNotifierProvider<UsuarioViewModel>(
          create: (ctx) => UsuarioViewModel(ctx.read<UsuarioRepository>())..load(),
        ),
        ChangeNotifierProxyProvider<UsuarioViewModel, RecordatorioPersonalViewModel>(
          create: (ctx) => RecordatorioPersonalViewModel(
            ctx.read<RecordatorioPersonalRepository>(),
          ),
          update: (_, usuario, reminders) =>
              reminders!..syncWithUserId(usuario.usuario?.idUsuario),
        ),
        ChangeNotifierProxyProvider<UsuarioViewModel, DomicilioViewModel>(
          create: (ctx) => DomicilioViewModel(ctx.read<DomicilioRepository>()),
          update: (_, usuarioVm, domicilioVm) =>
              domicilioVm!..syncWithUserId(usuarioVm.usuario?.idDireccion),
        ), 
        ChangeNotifierProvider(
          create: (ctx) => ResiduoViewmodel(ctx.read<ResiduoRepository>())..load(),
        ),
        ChangeNotifierProvider(
          create: (ctx) => CategoriaResiduosViewmodel(
            ctx.read<CategoriaResiduosRepository>(),
          )..load(),
        ),
        ChangeNotifierProvider(
          create: (context) => CategoriaNoticiasViewmodel(
            context.read<CategoriaNoticiasRepositories>(),
          )..load(),
        ),
      ],
      child: NotificationListener<ShellTabSelectionNotification>(
        onNotification: (notification) {
          _selectTab(notification.index);
          return true;
        },
        child: Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: List.generate(_pageBuilders.length, _buildTabNavigator),
          ),
          bottomNavigationBar: ButtomNavBar(
            selectedIndex: _selectedIndex,
            onTabSelected: _selectTab,
          ),
        ),
      ),
    );
  }
}
