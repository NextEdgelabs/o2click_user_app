class Content {
  final String url;
  final String docName;
  final String type;
  final String text;
  final String thumbnail;
  Content(
      {this.url = '',
      this.docName = '',
      required this.type,
      this.text = '',
      this.thumbnail = ''});

  static Content jsonToContent(Map contentData) => Content(
      url: contentData['url'] ?? '',
      docName:
          (contentData['type'] == 'Document' && contentData['docName'] == null)
              ? (contentData['url'].split('/').last)
              : contentData['docName'] ?? '',
      type: contentData['type'],
      text: contentData['text'] ?? '',
      thumbnail: contentData['thumbnail'] ?? '');
}
