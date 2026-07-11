
class RepositoryException implements Exception {
  final String message;

  RepositoryException(this.message);  
  @override
  String toString() {
    return message;
  }
}
//repository_exception.dart