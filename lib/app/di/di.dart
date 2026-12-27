import 'package:eco_ushuaia/features/auth/data/repositories/auth_usuario_repository_imp.dart';
import 'package:eco_ushuaia/features/auth/data/repositories/domicilio_repository_imp.dart';
import 'package:eco_ushuaia/features/auth/data/sources/remote/auth_usuario_remote_data_sources.dart';
import 'package:eco_ushuaia/features/auth/data/sources/remote/domicilio_remote_data_source.dart';
import 'package:eco_ushuaia/features/auth/data/sources/remote/usuarios_create_remote_data_source.dart';
import 'package:eco_ushuaia/features/auth/domain/repositories/auth_usuario_repository.dart';
import 'package:eco_ushuaia/features/auth/data/repositories/usuarios_create_repository_imp.dart';
import 'package:eco_ushuaia/features/auth/domain/repositories/domicilio_repository.dart';
import 'package:eco_ushuaia/features/auth/domain/repositories/usuario_create_repository.dart';
import 'package:eco_ushuaia/features/calendar/data/repositories/calendario_repository_imp.dart';
import 'package:eco_ushuaia/features/calendar/data/repositories/categoria_noticias_imp.dart';
import 'package:eco_ushuaia/features/calendar/data/repositories/recordatorio_personal_repository_imp.dart';
import 'package:eco_ushuaia/features/calendar/data/sources/calendario_remote_data_sources.dart';
import 'package:eco_ushuaia/features/calendar/data/sources/categoria_noticias_remote_data_sources.dart';
import 'package:eco_ushuaia/features/calendar/data/sources/recordatorio_personal_remote_data_source.dart';
import 'package:eco_ushuaia/features/calendar/domain/repositories/calendario_repositories.dart';
import 'package:eco_ushuaia/features/calendar/domain/repositories/categoria_noticias_repositories.dart';
import 'package:eco_ushuaia/features/calendar/domain/repositories/recordatorio_personal_repository.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/calendario_viewmodel.dart';
import 'package:eco_ushuaia/features/calendar/presentation/viewmodels/recordatorio_personal_viewmodel.dart';
import 'package:eco_ushuaia/features/map/data/repositories/categoria_residuos_repository_imp.dart';
import 'package:eco_ushuaia/features/map/data/repositories/contenedor_repository_imp.dart';
import 'package:eco_ushuaia/features/map/data/repositories/horario_recoleccion_filtros_repository_imp.dart';
import 'package:eco_ushuaia/features/map/data/repositories/medicion_sensor_repository_imp.dart';
import 'package:eco_ushuaia/features/map/data/repositories/residuo_repository_imp.dart';
import 'package:eco_ushuaia/features/map/data/repositories/usuario_contenedor_favoritos_repository_imp.dart';
import 'package:eco_ushuaia/features/map/data/repositories/zona_mapa_repository_imp.dart';
import 'package:eco_ushuaia/features/map/data/sources/remote/categoria_residuos_remote_data_source.dart';
import 'package:eco_ushuaia/features/map/data/sources/remote/contenedor_remote_data_source.dart';
import 'package:eco_ushuaia/features/map/data/sources/remote/horario_recoleccion_filtros_remote_data_sources.dart';
import 'package:eco_ushuaia/features/map/data/sources/remote/medicion_sensor_filters_remote.dart';
import 'package:eco_ushuaia/features/map/data/sources/remote/residuos_remote_data_source.dart';
import 'package:eco_ushuaia/features/map/data/sources/remote/usuario_contenedor_favoritos_remote_data_source.dart';
import 'package:eco_ushuaia/features/map/data/sources/remote/zona_mapa_remote_data_source.dart';
import 'package:eco_ushuaia/features/map/domain/repositories/categoria_residuos_repository.dart';
import 'package:eco_ushuaia/features/map/domain/repositories/contenedor_repository.dart';
import 'package:eco_ushuaia/features/map/domain/repositories/horario_recoleccion_filtros_repository.dart';
import 'package:eco_ushuaia/features/map/domain/repositories/medicion_sensor_repository.dart';
import 'package:eco_ushuaia/features/map/domain/repositories/residuo_repository.dart';
import 'package:eco_ushuaia/features/map/domain/repositories/usuario_contenedor_favoritos_repository.dart';
import 'package:eco_ushuaia/features/map/domain/repositories/zona_mapa_repository.dart';
import 'package:eco_ushuaia/features/map/presentation/viewmodels/map_quick_action_viewmodel.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../core/network/http_client.dart';
import '../../core/services/secure_storage/secure_storage_services.dart';

List<SingleChildWidget> _coreProviders() => [
  Provider<http.Client>(
    create: (_) => http.Client(),
    dispose: (_, client) => client.close(),
  ),
  Provider<SecureStorageServices>(create: (_) => SecureStorageServices()),
  ProxyProvider2<http.Client, SecureStorageServices, ApiClient>(
    update: (_, client, secureStorage, _) => ApiClient(client, secureStorage),
  ),
];

List<SingleChildWidget> _residuosProviders() => [
  ProxyProvider<ApiClient, ResiduosRemoteDataSource>(
    update: (_, api, _) => ResiduosRemoteDataSource(api),
  ),
  ProxyProvider<ResiduosRemoteDataSource, ResiduoRepository>(
    update: (_, ds, _) => ResiduoRepositoryImp(ds),
  ),
];

List<SingleChildWidget> _contenedoresProviders() => [
  ProxyProvider<ApiClient, ContenedorRemoteDataSource>(
    update: (_, api, _) => ContenedorRemoteDataSource(api),
  ),
  ProxyProvider<ContenedorRemoteDataSource, ContenedorRepository>(
    update: (_, ds, _) => ContenedorRepositoryImp(ds),
  ),
];

List<SingleChildWidget> _medicionesSensorProviders() => [
  ProxyProvider<ApiClient, MedicionSensorFiltersRemote>(
    update: (_, api, _) => MedicionSensorFiltersRemote(api),
  ),
  ProxyProvider<MedicionSensorFiltersRemote, MedicionSensorRepository>(
    update: (_, ds, _) => MedicionSensorRepositoryImp(ds),
  ),
];

List<SingleChildWidget> _usuariosContenedoresFavoritosProviders() => [
  ProxyProvider<ApiClient, UsuarioContenedorFavoritosRemoteDataSource>(
    update: (_, api, _) => UsuarioContenedorFavoritosRemoteDataSource(api),
  ),
  ProxyProvider<
    UsuarioContenedorFavoritosRemoteDataSource,
    UsuarioContenedorFavoritosRepository
  >(update: (_, ds, _) => UsuarioContenedorFavoritosRepositoryImp(ds)),
];

List<SingleChildWidget> _usuariosCreateProviders() => [
  ProxyProvider<ApiClient, UsuariosCreateRemoteDataSource>(
    update: (_, api, _) => UsuariosCreateRemoteDataSource(api),
  ),
  ProxyProvider<UsuariosCreateRemoteDataSource, UsuariosCreateRepository>(
    update: (_, ds, _) => UsuariosCreateRepositoryImp(ds),
  ),
];

List<SingleChildWidget> _domiciliosProviders() => [
  ProxyProvider<ApiClient, DomicilioRemoteDataSource>(
    update: (_, api, _) => DomicilioRemoteDataSource(api),
  ),
  ProxyProvider<DomicilioRemoteDataSource, DomicilioRepository>(
    update: (_, ds, _) => DomicilioRepositoryImp(ds),
  ),
];

List<SingleChildWidget> _authProviders() => [
  ProxyProvider2<
    ApiClient,
      SecureStorageServices,
    AuthUsuarioRemoteDataSources
  >(
    update: (_, api, secureStorage, _) =>
        AuthUsuarioRemoteDataSources(api, secureStorage),
  ),
  ProxyProvider<AuthUsuarioRemoteDataSources, AuthUsuarioRepository>(
    update: (_, ds, _) => AuthUsuarioRepositoryImp(ds),
  ),
];

List<SingleChildWidget> _calendarioProviders() => [
  ProxyProvider<ApiClient, CalendarioRemoteDataSources>(
    update: (_, api, _) => CalendarioRemoteDataSources(api),
  ),
  ProxyProvider<CalendarioRemoteDataSources, CalendarioRepository>(
    update: (_, ds, _) => CalendarioRepositoryImp(ds),
  ),
  ChangeNotifierProvider<CalendarioViewmodel>(
    create: (ctx) =>
        CalendarioViewmodel(ctx.read<CalendarioRepository>())..load(),
  ),
  ProxyProvider<ApiClient, RecordatorioPersonalRemoteDataSource>(
    update: (_, api, _) => RecordatorioPersonalRemoteDataSource(api),
  ),
  ProxyProvider<
    RecordatorioPersonalRemoteDataSource,
    RecordatorioPersonalRepository
  >(update: (_, ds, _) => RecordatorioPersonalRepositoryImp(ds)),
  ChangeNotifierProvider<RecordatorioPersonalViewModel>(
    create: (ctx) => RecordatorioPersonalViewModel(
      ctx.read<RecordatorioPersonalRepository>(),
    ),
  ),
];

List<SingleChildWidget> _categoriaNoticiasProviders() => [
  ProxyProvider<ApiClient, CategoriaNoticiasRemoteDataSources>(
    update: (_, api, _) => CategoriaNoticiasRemoteDataSources(api),
  ),
  ProxyProvider<
    CategoriaNoticiasRemoteDataSources,
    CategoriaNoticiasRepositories
  >(update: (_, ds, _) => CategoriaNoticiasImp(ds)),
];

List<SingleChildWidget> _categoriaResiduosProviders() => [
  ProxyProvider<ApiClient, CategoriaResiduosRemoteDataSource>(
    update: (_, api, _) => CategoriaResiduosRemoteDataSource(api),
  ),
  ProxyProvider<CategoriaResiduosRemoteDataSource, CategoriaResiduosRepository>(
    update: (_, ds, _) => CategoriaResiduosRepositoryImp(ds),
  ),
];

List<SingleChildWidget> _horarioRecoleccionFiltrosProviders() => [
  ProxyProvider<ApiClient, HorarioRecoleccionFiltrosRemoteDataSources>(
    update: (_, api, _) => HorarioRecoleccionFiltrosRemoteDataSources(api),
  ),
  ProxyProvider<
    HorarioRecoleccionFiltrosRemoteDataSources,
    HorarioRecoleccionFiltrosRepository
  >(update: (_, ds, _) => HorarioRecoleccionFiltrosRepositoryImp(ds)),
];

List<SingleChildWidget> _zonasMapaProviders() => [
  ProxyProvider<ApiClient, ZonaMapaRemoteDataSource>(
    update: (_, api, _) => ZonaMapaRemoteDataSource(api),
  ),
  ProxyProvider<ZonaMapaRemoteDataSource, ZonaMapaRepository>(
    update: (_, ds, _) => ZonaMapaRepositoryImp(ds),
  ),
  ChangeNotifierProvider<MapQuickActionViewmodel>(
    create: (_) => MapQuickActionViewmodel(),
  ),
];

List<SingleChildWidget> buildAppProviders() => [
  ..._coreProviders(),
  ..._residuosProviders(),
  ..._contenedoresProviders(),
  ..._medicionesSensorProviders(),
  ..._usuariosContenedoresFavoritosProviders(),
  ..._usuariosCreateProviders(),
  ..._domiciliosProviders(),
  ..._authProviders(),
  ..._calendarioProviders(),
  ..._categoriaNoticiasProviders(),
  ..._categoriaResiduosProviders(),
  ..._horarioRecoleccionFiltrosProviders(),
  ..._zonasMapaProviders(),
];
