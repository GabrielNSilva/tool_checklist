class Ferramenta {
  final int? id;
  final String nome;

  Ferramenta({
    this.id,
    required this.nome,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
    };
  }

  factory Ferramenta.fromMap(Map<String, dynamic> map) {
    return Ferramenta(
      id: map['id'] as int?,
      nome: map['nome'] as String,
    );
  }

  Ferramenta copyWith({
    int? id,
    String? nome,
  }) {
    return Ferramenta(
      id: id ?? this.id,
      nome: nome ?? this.nome,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Ferramenta && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

