import '../../main.dart';
import '../models/common_model.dart';
import '../models/home/daily_checkin_model.dart';
import '../models/home/dashboard_model.dart';
import '../models/home/plans_model.dart';
import '../models/notifications/notifications_model.dart';
import '../network/base/base_repository.dart';
import '../network/enums/request_type.dart';
import '../network/models/api_response.dart';

class HomeRepo extends BaseRepository {
  Future<ApiResponse<dynamic>> getDashboard({required String url}) async {
    final response = await networkService.request(url: url, requestType: RequestType.get);

    if (response.data == null) {
      return ApiResponse.failure(message: response.message);
    }

    try {
      DashboardModel model = DashboardModel.fromJson(response.data);

      if (model.success == true) {
        return ApiResponse.success(data: model, message: model.message ?? "");
      } else {
        return ApiResponse.failure(message: model.message ?? "");
      }
    } catch (e) {
      appLog(name: "HomeRepo getDashboard Exception", e.toString());
      return ApiResponse.failure(message: e.toString());
    }
  }

  Future<ApiResponse<dynamic>> getDailyCheckin({required String url}) async {
    final response = await networkService.request(url: url, requestType: RequestType.get);

    if (response.data == null) {
      return ApiResponse.failure(message: response.message);
    }

    try {
      DailyCheckinModel model = DailyCheckinModel.fromJson(response.data);

      if (model.success == true) {
        return ApiResponse.success(data: model, message: model.message ?? "");
      } else {
        return ApiResponse.failure(message: model.message ?? "");
      }
    } catch (e) {
      appLog(name: "HomeRepo getDailyCheckin Exception", e.toString());
      return ApiResponse.failure(message: e.toString());
    }
  }

  Future<ApiResponse<dynamic>> saveDailyCheckins({
    required String url,
    required Map<String, dynamic> body,
  }) async {
    final response = await networkService.request(
      requestType: RequestType.post,
      url: url,
      body: body,
    );

    if (response.data == null) {
      return ApiResponse.failure(message: response.message);
    }

    try {
      CommonModel model = CommonModel.fromJson(response.data);

      if (model.success == true) {
        return ApiResponse.success(data: model, message: model.message ?? "");
      } else {
        return ApiResponse.failure(message: model.message ?? "");
      }
    } catch (e) {
      appLog(name: "HomeRepo saveDailyCheckins Exception", e.toString());
      return ApiResponse.failure(message: e.toString());
    }
  }

  Future<ApiResponse<dynamic>> syncHealthData({
    required String url,
    required Map<String, dynamic> body,
  }) async {
    final response = await networkService.request(
      requestType: RequestType.post,
      url: url,
      body: body,
    );

    if (response.data == null) {
      return ApiResponse.failure(message: response.message);
    }

    try {
      CommonModel model = CommonModel.fromJson(response.data);

      if (model.success == true) {
        return ApiResponse.success(data: model, message: model.message ?? "");
      } else {
        return ApiResponse.failure(message: model.message ?? "");
      }
    } catch (e) {
      appLog(name: "HomeRepo syncHealthData Exception", e.toString());
      return ApiResponse.failure(message: e.toString());
    }
  }

  Future<ApiResponse<dynamic>> getNotifications({required String url}) async {
    final response = await networkService.request(url: url, requestType: RequestType.get);

    if (response.data == null) {
      return ApiResponse.failure(message: response.message);
    }

    try {
      NotificationsModel model = NotificationsModel.fromJson(response.data);

      if (model.success == true) {
        return ApiResponse.success(data: model, message: model.message ?? "");
      } else {
        return ApiResponse.failure(message: model.message ?? "");
      }
    } catch (e) {
      appLog(name: "HomeRepo getNotifications Exception", e.toString());
      return ApiResponse.failure(message: e.toString());
    }
  }

  Future<ApiResponse<dynamic>> markNotificationRead({
    required String url,
    Map<String, dynamic>? body,
  }) async {
    final response = await networkService.request(
      url: url,
      requestType: RequestType.post,
      body: body ?? {},
    );

    if (response.data == null) {
      return ApiResponse.failure(message: response.message);
    }

    try {
      CommonModel model = CommonModel.fromJson(response.data);

      if (model.success == true) {
        return ApiResponse.success(data: model, message: model.message ?? "");
      } else {
        return ApiResponse.failure(message: model.message ?? "");
      }
    } catch (e) {
      appLog(name: "HomeRepo markNotificationRead Exception", e.toString());
      return ApiResponse.failure(message: e.toString());
    }
  }

  Future<ApiResponse<dynamic>> getPlans({
    required String url,
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await networkService.request(
      url: url,
      requestType: RequestType.get,
      queryParameters: queryParameters,
    );

    if (response.data == null) {
      return ApiResponse.failure(message: response.message);
    }

    try {
      PlansModel model = PlansModel.fromJson(response.data);

      if (model.success == true) {
        return ApiResponse.success(data: model, message: model.message ?? "");
      } else {
        return ApiResponse.failure(message: model.message ?? "");
      }
    } catch (e) {
      appLog(name: "HomeRepo getPlans Exception", e.toString());
      return ApiResponse.failure(message: e.toString());
    }
  }

  Future<ApiResponse<dynamic>> completeHomeTour({
    required String url,
  }) async {
    final response = await networkService.request(
      url: url,
      requestType: RequestType.post,
      body: {},
    );

    if (response.data == null) {
      return ApiResponse.failure(message: response.message);
    }

    try {
      CommonModel model = CommonModel.fromJson(response.data);

      if (model.success == true) {
        return ApiResponse.success(data: model, message: model.message ?? "");
      } else {
        return ApiResponse.failure(message: model.message ?? "");
      }
    } catch (e) {
      appLog(name: "HomeRepo completeHomeTour Exception", e.toString());
      return ApiResponse.failure(message: e.toString());
    }
  }
}
