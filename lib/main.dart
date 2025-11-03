import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp( MyApp() );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home : Scaffold(
        appBar: AppBar(
          title : Text('Http Request Tester'),
        ),
        body : RequestTester(),
      ),
    );
  }
}  // MyApp 

class RequestTester extends StatefulWidget {
  @override
  State<RequestTester> createState() => _RequestTesterState();
}

class _RequestTesterState extends State<RequestTester> {
  // 상태관련 변수
  final TextEditingController  urlController    = TextEditingController();
  final TextEditingController  resultController = TextEditingController();
  final TextEditingController  dataController   = TextEditingController();

  String  selectedMethod  = 'GET';

  get  onPressed => null;  // Getter

  // http 요청 수행
  Future<void>  performRequest() async {
    String  url         =  urlController.text.trim();   // url
    String  requestData =  dataController.text.trim(); // 파라미터 json

    // URL 이 비어있을때 경고메세지를 출려
    if( url.isEmpty ) {
      setState(() {
        resultController.text = 'URL을 입력하세요';
      });
      return;
    }

    // http 라이브러리 추가
    try {
      http.Response  response;

      switch( selectedMethod  ) {
        case 'GET':
          response = await http.get(
            Uri.parse(url),
            headers: {'Content-type':'applciation/json'},
          );
        default:
          throw Exception('Invalid method');
      }

      // 음답처리
      if( response.statusCode >= 200
          && response.statusCode < 300 ) {
        setState(() {
          resultController.text
          = const JsonEncoder.withIndent(' ')
              .convert(jsonDecode(response.body)) ;
        });
      } else {
        setState(() {
          resultController.text =
          'Error:${response.statusCode}\n${response.reasonPhrase }';
        });
      }
    } catch ( e ) {
      setState(() {
        resultController.text = 'Error 발생 : $e';
      });
    }


  }

  // 디자인
  @override
  Widget build(BuildContext context) {
    return  Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Row(
            children: [
              DropdownButton<String> (   // <select>
                value: selectedMethod,   // GET
                items: ['GET', 'POST', 'DELETE', 'PATCH']
                    .map( (method) => DropdownMenuItem(  // <option>
                  child : Text(method),
                  value : method,
                )
                )   // map
                    .toList(),

                onChanged: (value) {
                  setState(() {
                    selectedMethod  = value!;
                  });
                },
              ),

              SizedBox( width: 10, ),

              // 조회 버튼
              ElevatedButton(
                onPressed: performRequest,
                child: Text('조회'),
              ),
            ],
          ),

          SizedBox(height: 20,),

          // 파라미터 입력 텍스트
          TextField(    // input type="text"
            controller: dataController,
            decoration: InputDecoration(
              border : OutlineInputBorder(),
              hintText: '추가할 옵션을 JSON 형식으로 입력하세요',
            ),
            maxLines: 5,  // 여러줄 입력 :Textarea rows="5"
          ),

          SizedBox(height: 20,),

          // 결과화면
          Expanded(   // 화면의 남은 공간만큼 맞춘다 연당
            child: TextField(
              controller: resultController,
              maxLines: null,   // null : 무제한
              expands: true,
              readOnly: true,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'JSON 결과가 출력됩니다',
              ),
            ),
          ),

        ],
      ),
    );
  }
}




