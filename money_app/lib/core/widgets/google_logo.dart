import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Logo "G" bốn màu chính thức của Google — theo brand guideline, nút "Đăng nhập bằng
/// Google" phải dùng đúng icon này, không phải icon tự vẽ hay biểu tượng chữ G thường.
class GoogleLogo extends StatelessWidget {
  final double size;

  const GoogleLogo({super.key, this.size = 20});

  static const _svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">
  <path fill="#4285F4" d="M23.766 12.2764c0-.9175-.0824-1.7995-.2358-2.6459H12.24v5.0084h6.4914c-.2799 1.5091-1.1332 2.7871-2.4143 3.644v3.0037h3.9101c2.2867-2.1055 3.6067-5.2029 3.6067-8.8862z"/>
  <path fill="#34A853" d="M12.24 24c3.24 0 5.9556-1.0742 7.9403-2.9037l-3.9101-3.0037c-1.0838.7276-2.4707 1.1747-4.0302 1.1747-3.1301 0-5.7752-2.1136-6.7284-4.9576H1.4658v3.0956C3.4436 21.4855 7.4874 24 12.24 24z"/>
  <path fill="#FBBC05" d="M5.5116 14.3092c-.24-.7276-.3776-1.5085-.3776-2.3092s.1376-1.5816.3776-2.3092V6.5952H1.4658C.5323 8.3416 0 10.1085 0 12s.5323 3.6584 1.4658 5.4048l4.0458-3.0956z"/>
  <path fill="#EA4335" d="M12.24 4.7581c1.7592 0 3.3369.6111 4.5883 1.7852l3.4362-3.4362C18.1932.9932 15.4776 0 12.24 0 7.4874 0 3.4436 2.5145 1.4658 6.5952l4.0458 3.0956C6.4648 6.8717 9.1099 4.7581 12.24 4.7581z"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(_svg, width: size, height: size);
  }
}
