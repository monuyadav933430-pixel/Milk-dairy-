# मिल्क डेयरी — Android Flutter Starter

यह मननपुर के लिए शुरुआती Android ऐप UI प्रोजेक्ट है।

## तय कीमतें
- गाय का दूध: ₹60/लीटर
- भैंस का दूध: ₹70/लीटर
- मात्रा: 0.5 लीटर के चरण में
- डिलीवरी क्षेत्र: मननपुर
- पेमेंट: केवल ऑनलाइन (अभी जोड़ा नहीं गया)

## चलाने के लिए
1. कंप्यूटर पर Flutter SDK और Android Studio इंस्टॉल करें।
2. नया Flutter project बनाएं या इस फोल्डर को खोलें।
3. `flutter pub get` चलाएं।
4. `flutter run` चलाएं।

## अभी क्या काम करता है?
- दूध की मात्रा चुनना
- कीमत के अनुसार कुल बिल
- ग्राहक का नाम, मोबाइल और पता भरना
- एक बार / रोजाना ऑर्डर चुनना
- ऑर्डर सारांश का डेमो

## अभी क्या बाकी है?
- Firebase project बनाकर Android app से जोड़ना
- Firebase Authentication और Firestore security rules
- सर्वर/Cloud Functions से ऑर्डर बनाना
- Razorpay payment gateway को server-side order creation और signature verification के साथ जोड़ना
- Admin dashboard, delivery status और notifications
- वास्तविक डिलीवरी क्षेत्र/पिनकोड की पुष्टि

## सुरक्षा
Razorpay Key Secret या Firebase Admin credentials को Android ऐप में कभी न रखें।
पेमेंट सफल तभी मानें जब आपके सुरक्षित backend पर Razorpay signature/webhook verify हो जाए।
वास्तविक payment account और KYC किसी अधिकृत वयस्क/व्यवसाय के नाम से सेटअप करें।
