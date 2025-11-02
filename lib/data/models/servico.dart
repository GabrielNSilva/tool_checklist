class Servico {
  final int? id;
  final String nome;
  final String? descricao;

  Servico({
    this.id,
    required this.nome,
    this.descricao,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'descricao': descricao,
    };
  }

  factory Servico.fromMap(Map<String, dynamic> map) {
    return Servico(
      id: map['id'] as int?,
      nome: map['nome'] as String,
      descricao: map['descricao'] as String?,
    );
  }

  Servico copyWith({
    int? id,
    String? nome,
    String? descricao,
  }) {
    return Servico(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      descricao: descricao ?? this.descricao,
    );
  }
}

