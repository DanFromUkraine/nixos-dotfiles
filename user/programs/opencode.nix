{
  config,
  ...
}:
{
  programs.opencode = {
    enable = true;

    settings = {
      "$schema" = "https://opencode.ai/config.json";

      model = "engy/deepseek-v4.1-flash";

      providers = {
        kimi = {
          name = "kimi";
          package = "@opencode/ai/providers/openai-compatible";
          settings = {
            baseURL = "https://api.kimi.ai/coding/v1";
            apiKey = "KIMI_API_KEY";
          };
        };
        engy = {
          name = "engy";
          package = "@opencode/ai/providers/openai-compatible";
          settings = {
            baseURL = "https://api.engy.ai/v1";
            apiKey = "ENGY_API_KEY";
          };
        };
      };

      plugins = [
        {
          package = "@heretek-ai/opencode-searxng";
          options = {
            baseUrl = "http://127.0.0.1:2202";
            categories = "general";
            language = "all";
            safesearch = 0;
            maxResults = 8;
            timeoutMs = 30000;
          };
        }
      ];
      websearch.provider = "searxng";
    };

    commands = {
    };
  };

  xdg.configFile = {
    "opencode/AGENTS.md".source = ./assets/baseAgentsInstructions.md;
    "opencode/skills/quick-research/SKILL.md".source = ./assets/skills/research/index.md;
    "opencode/skills/deep-research/SKILL.md".source = ./assets/skills/deep-research/SKILL.md;
    "opencode/skills/deep-research/references/evidence-card.md".source =
      ./assets/skills/deep-research/references/evidence-card.md;
    "opencode/skills/deep-research/references/report-template.md".source =
      ./assets/skills/deep-research/references/report-template.md;
    "opencode/skills/deep-research/references/scout.md".source =
      ./assets/skills/deep-research/references/scout.md;
    "opencode/skills/deep-research/references/verifier.md".source =
      ./assets/skills/deep-research/references/verifier.md;
    "opencode/skills/explain/SKILL.md".source = ./assets/skills/explain/index.md;
    "opencode/skills/merge-migration/SKILL.md".source = ./assets/skills/merge-migration/index.md;
  };
}
