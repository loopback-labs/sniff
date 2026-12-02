import Foundation


struct LLMModelOption: Identifiable, Hashable {
  let id: String
  let displayName: String
  let supportsVision: Bool
  /// Whether the model accepts a thinking/reasoning-effort parameter. Legacy reasoning models that
  /// only take a fixed token budget count as false — the budget floor (1024) exceeds the token cap
  /// of the shortest prompt modes, so there is nothing sensible to send.
  let supportsThinkingLevel: Bool

  init(
    id: String,
    displayName: String? = nil,
    supportsVision: Bool,
    supportsThinkingLevel: Bool = true
  ) {
    self.id = id
    self.displayName = displayName ?? id
    self.supportsVision = supportsVision
    self.supportsThinkingLevel = supportsThinkingLevel
  }
}

enum LLMModelCatalog {
  private static let openAIModelOptions: [LLMModelOption] = [
    // source: https://platform.openai.com/docs/models
    LLMModelOption(id: "gpt-6-luna", displayName: "GPT-6 Luna", supportsVision: true),
    LLMModelOption(id: "gpt-6.1-terra", displayName: "GPT-6.1 Terra", supportsVision: true),
    LLMModelOption(id: "gpt-6.2-sol", displayName: "GPT-6.2 Sol", supportsVision: true),
    LLMModelOption(id: "gpt-6.2-astra", displayName: "GPT-6.2 Astra", supportsVision: true),
  ]

  private static let chatgptModelIds: Set<String> = [
    "gpt-6-luna",
    "gpt-6.1-terra",
    "gpt-6.2-sol",
    "gpt-6.2-astra",
  ]

  static func models(for provider: LLMProvider) -> [LLMModelOption] {
    switch provider {
    case .openai:
      return openAIModelOptions
    case .chatgpt:
      return openAIModelOptions.filter { chatgptModelIds.contains($0.id) }
    case .claude:
      return [
        // source: https://platform.claude.com/docs/en/about-claude/models/overview
        LLMModelOption(id: "claude-sonnet-5-5", displayName: "Sonnet 5.5", supportsVision: true),
        LLMModelOption(id: "claude-opus-5-5", displayName: "Opus 5.5", supportsVision: true),
        LLMModelOption(id: "claude-fable-5-2", displayName: "Fable 5.2", supportsVision: true),
      ]
    case .gemini:
      return [
        // Source: https://aistudio.google.com/docs/models
        LLMModelOption(id: "gemini-4-hydrogen", displayName: "Gemini 4 Hydrogen", supportsVision: true),
        LLMModelOption(id: "gemini-4-argon", displayName: "Gemini 4 Argon", supportsVision: true),
        LLMModelOption(id: "gemini-4-neon", displayName: "Gemini 4 Neon", supportsVision: true),
        LLMModelOption(id: "gemini-4-carbon", displayName: "Gemini 4 Carbon", supportsVision: true),
      ]
    }
  }

  static func defaultModelId(for provider: LLMProvider) -> String {
    models(for: provider).first?.id ?? openAIModelOptions.first?.id ?? "gpt-6-luna"
  }

  /// Falls back to the provider's default rather than returning nil so callers never have to decide
  /// what an unrecognized model id means — the caller already resolved it through this catalog.
  static func option(provider: LLMProvider, modelId: String) -> LLMModelOption {
    let options = models(for: provider)
    return options.first(where: { $0.id == modelId })
      ?? options.first
      ?? LLMModelOption(id: modelId, supportsVision: false, supportsThinkingLevel: false)
  }

  static func supportsVision(provider: LLMProvider, modelId: String) -> Bool {
    option(provider: provider, modelId: modelId).supportsVision
  }

  static func isValidModelId(_ modelId: String, for provider: LLMProvider) -> Bool {
    models(for: provider).contains(where: { $0.id == modelId })
  }

  static func savedModelId(for provider: LLMProvider) -> String? {
    UserDefaults.standard.string(forKey: UserDefaultsKeys.llmModelId(for: provider))
  }

  static func loadOrDefaultModelId(for provider: LLMProvider) -> String {
    if let saved = savedModelId(for: provider), isValidModelId(saved, for: provider) {
      return saved
    }
    return defaultModelId(for: provider)
  }

  static func saveModelId(_ modelId: String, for provider: LLMProvider) {
    UserDefaults.standard.set(modelId, forKey: UserDefaultsKeys.llmModelId(for: provider))
  }
}
