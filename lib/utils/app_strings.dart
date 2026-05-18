class AppStrings {
  // Tipos de Conversores
  static const String monophase = 'Monofásico';
  static const String threephase = 'Trifásico';

  // CACC - Conversores CA/CC
  static const String caccHalfWave = 'Meia Onda';
  static const String caccFullWave = 'Onda Completa';
  static const String rLoad = 'Carga R';
  static const String rlLoad = 'Carga RL';
  static const String rcLoad = 'Carga RC com Diodo de Roda Livre';

  // CCCC - Conversores CC/CC
  static const String ccccRLoad = 'Carga R';
  static const String ccccRLLoad = 'Carga RL';
  static const String ccccLCFilter = 'Filtro LC';
  
  // CCCA - Conversores CC/CA
  static const String cccaStar = 'Estrela';
  static const String cccaDelta = 'Delta (Triângulo)';

  // Campos de Dados
  static const String dataVoltageSource = 'Tensão da Fonte';
  static const String dataVoltagePeak = 'Tensão de Pico';
  static const String dataResistance = 'Resistência';
  static const String dataVoltageOscilation = 'Ondulação (ΔVo)';
  static const String dataCapacitance = 'Capacitância';
  static const String dataFrequency = 'Frequência';
  static const String dataPower = 'Potência Média';
  static const String dataPowerRMS = 'Potência RMS';
  
  static const String dataInputVoltage = 'Tensão de Entrada';
  static const String dataOutputVoltage = 'Tensão de Saída';
  static const String dataDutyCycle = 'Ciclo de Trabalho';
  static const String dataLoadInductance = 'Indutância da Carga';
  static const String dataFilterInductance = 'Indutância do Filtro';
  static const String dataFilterCapacitance = 'Capacitância do Filtro';
  static const String dataCurrentOscilation = 'Ondulação da Corrente (ΔIo)';
  static const String dataSwitchingFrequency = 'Frequência de Chaveamento';

  static const String dataAmplitudeModulation = 'Índice de Modulação de Amplitude';
  static const String dataReferenceFrequency = 'Frequência de Referência';
}