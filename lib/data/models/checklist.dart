class Checklist {
  final int? id;
  final DateTime dataCriacao;

  Checklist({
    this.id,
    DateTime? dataCriacao,
  }) : dataCriacao = dataCriacao ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'data_criacao': dataCriacao.toIso8601String(),
    };
  }

  factory Checklist.fromMap(Map<String, dynamic> map) {
    return Checklist(
      id: map['id'] as int?,
      dataCriacao: DateTime.parse(map['data_criacao'] as String),
    );
  }
}

class ChecklistFerramenta {
  final int? id;
  final int checklistId;
  final int ferramentaId;
  final String status; // 'pendente' ou 'ok'
  final String? ferramentaNome;

  ChecklistFerramenta({
    this.id,
    required this.checklistId,
    required this.ferramentaId,
    this.status = 'pendente',
    this.ferramentaNome,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'checklist_id': checklistId,
      'ferramenta_id': ferramentaId,
      'status': status,
    };
  }

  factory ChecklistFerramenta.fromMap(Map<String, dynamic> map) {
    return ChecklistFerramenta(
      id: map['id'] as int?,
      checklistId: map['checklist_id'] as int,
      ferramentaId: map['ferramenta_id'] as int,
      status: map['status'] as String? ?? 'pendente',
      ferramentaNome: map['ferramenta_nome'] as String?,
    );
  }

  ChecklistFerramenta copyWith({
    int? id,
    int? checklistId,
    int? ferramentaId,
    String? status,
    String? ferramentaNome,
  }) {
    return ChecklistFerramenta(
      id: id ?? this.id,
      checklistId: checklistId ?? this.checklistId,
      ferramentaId: ferramentaId ?? this.ferramentaId,
      status: status ?? this.status,
      ferramentaNome: ferramentaNome ?? this.ferramentaNome,
    );
  }
}

