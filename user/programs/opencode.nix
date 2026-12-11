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

      mcp.servers.exa = {
        type = "remote";
        url = "https://mcp.exa.ai/mcp?tools=web_search_exa,web_fetch_exa,web_search_advanced_exa&defaultSearchType=lite";
        oauth = false;
        headers."x-api-key" = "{env:EXA_API_KEY}";
      };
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
