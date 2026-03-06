import '../models/product.dart';
import '../models/chat.dart';

class MockData {
  // МОК ДАННЫЕ ПРОФИЛЯ
  static Map<String, dynamic> currentUser = {
    "name": "Иван Дизайнеров",
    "since": "2023",
    "sellerRating": "4.9",
    "buyerRating": "5.0",
    "closedDeals": [
      {"name": "Стол лофт дубовый", "price": "12 000 ₽", "date": "Доставлено 12 мая"},
      {"name": "Светильник неон", "price": "3 500 ₽", "date": "Доставлено 5 мая"},
    ],
    // Базовые адреса для экрана "Мои адреса"
    "addresses": [
      {
        "id": "1",
        "label": "Дом",
        "city": "Москва",
        "street": "ул. Тверская, д. 10",
        "apartment": "кв. 15",
        "comment": "Подъезд 3, домофон 123"
      },
      {
        "id": "2",
        "label": "Офис",
        "city": "Москва",
        "street": "БЦ \"Арта\", офис 402",
        "apartment": "",
        "comment": "Пропуск на рецепции"
      },
    ],
    // История заказов (read-only)
    "orders": [
      {
        "id": "101",
        "title": "Дизайнерское кресло",
        "total": "24 500 ₽",
        "date": "12 мая 2025",
        "status": "Доставлено"
      },
      {
        "id": "102",
        "title": "Кроссовки Nike Air",
        "total": "15 000 ₽",
        "date": "5 мая 2025",
        "status": "Доставлено"
      },
      {
        "id": "103",
        "title": "Игровая приставка",
        "total": "45 500 ₽",
        "date": "Ожидается завтра",
        "status": "В пути"
      },
    ],
  };

  // МОК ДАННЫЕ ЧАТОВ
  static List<Chat> chats = [
    Chat(
      id: "1", 
      storeName: "Мебель Плюс", 
      messages: [
        Message(text: "Здравствуйте! Когда удобно доставить кресло?", isMine: false, time: "14:05"),
        Message(text: "Давайте завтра после 18:00", isMine: true, time: "14:10"),
      ]
    ),
    Chat(
      id: "2", 
      storeName: "Street Beat", 
      messages: [
        Message(text: "Ваш заказ передан в доставку курьеру.", isMine: false, time: "Вчера"),
      ]
    ),
  ];

  // МОК ДАННЫЕ ТОВАРОВ
  static List<Product> products = [
    Product(
      id: "1",
      name: "Тестовая уточка",
      price: 500,
      category: "Декор", // Категория
      description: "Легендарная желтая уточка. Идеально подходит для проверки освещения.",
      characteristics: {"Материал": "Пластик", "Цвет": "Желтый", "Вес": "50 г"},
      modelUrl: "https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/master/2.0/Duck/glTF-Binary/Duck.glb",
      sellerName: "AR Lab Store",  
      sellerRating: 4.8,
      sellerOrders: 124,
      reviewsCount: 42,
      distance: "5 км от вас",
      scale: 0.2,
      hasArModel: true,
      color: "Желтый",
    ),
    Product(
      id: "2",
      name: "Кроссовки Nike Air",
      price: 15000,
      category: "Обувь", // Категория
      description: "Оригинальные кроссовки. Примерьте в AR, чтобы понять размер.",
      characteristics: {"Размер": "42, 43, 44", "Сезон": "Лето", "Материал": "Текстиль"},
      modelUrl: "https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/master/2.0/MaterialsVariantsShoe/glTF-Binary/MaterialsVariantsShoe.glb",
      sellerName: "Street Beat",    
      sellerRating: 4.9,
      sellerOrders: 5430,
      reviewsCount: 890,
      distance: "12 км от вас",
      scale: 0.5,
      hasArModel: true,
      color: "Белый",
    ),
    Product(
      id: "3",
      name: "Дизайнерское кресло",
      price: 24000,
      category: "Мебель", // Категория
      description: "Кресло в стиле лофт. Проверьте, влезет ли оно в комнату.",
      characteristics: {"Высота": "120 см", "Ширина": "80 см", "Каркас": "Дерево"},
      modelUrl: "https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/master/2.0/SheenChair/glTF-Binary/SheenChair.glb",
      sellerName: "Мебель Плюс",    
      sellerRating: 4.5,
      sellerOrders: 89,
      reviewsCount: 12,
      distance: "40 км (склад)",
      scale: 0.2,
      hasArModel: true,
      color: "Коричневый",
    ),
    Product(
      id: "4",
      name: "Игровая приставка",
      price: 45000,
      category: "Техника", // Категория
      description: "Поставь на тумбочку в AR, чтобы понять габариты.",
      characteristics: {"Память": "1 ТБ", "Цвет": "Белый", "Геймпады": "1 шт"},
      modelUrl: "https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Models/master/2.0/Box/glTF-Binary/Box.glb",
      sellerName: "GameStore",    
      sellerRating: 4.7,
      sellerOrders: 320,
      reviewsCount: 65,
      distance: "2 км от вас",
      scale: 0.1,
      hasArModel: true,
      color: "Белый",
    ),
  ];
}