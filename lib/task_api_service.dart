import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'task_api_model.dart';

part 'task_api_service.g.dart';

// Menggunakan Mock API JSONPlaceholder untuk simulasi CRUD
@RestApi(baseUrl: 'https://jsonplaceholder.typicode.com/')
abstract class TaskApiService {
  factory TaskApiService(Dio dio, {String baseUrl}) = _TaskApiService;

  // CREATE (POST)
  @POST('/todos')
  Future<TaskDto> createTask(@Body() TaskDto task);

  // READ (GET All)
  @GET('/todos')
  Future<List<TaskDto>> getTasks();

  // READ (GET One)
  @GET('/todos/{id}')
  Future<TaskDto> getTaskById(@Path('id') int id);

  // UPDATE (PUT)
  @PUT('/todos/{id}')
  Future<TaskDto> updateTask(@Path('id') int id, @Body() TaskDto task);

  // DELETE (DELETE)
  @DELETE('/todos/{id}')
  Future<void> deleteTask(@Path('id') int id);
}