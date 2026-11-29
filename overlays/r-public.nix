# Public CRAN R package fixes — upstream candidates.
#
# Returns the `rPackages.overrides` entries for public packages (as opposed to
# the org's own packages, which come straight from lib/orgPackages.nix). Both
# are merged into a single `rPackages.override` in overlays/default.nix, because
# calling `rPackages.override` twice would clobber the earlier `overrides`.
{pkgs}: {
  # nixpkgs' arrow-cpp has GCS/S3 (enableGcs defaults on), but the R `arrow`
  # bindings' configure misdetects it (ArrowOptions.cmake writes "TRUE" where the
  # configure expects "ON"), so R arrow reports "built without GCS support".
  # Force the feature macros and a full (non-minimal) build so GCS/S3 are in.
  arrow = pkgs.rPackages.arrow.overrideAttrs (old: {
    env =
      (old.env or {})
      // {
        ARROW_R_CXXFLAGS = "-DARROW_R_WITH_GCS -DARROW_R_WITH_S3";
        LIBARROW_MINIMAL = "false";
        ARROW_USE_PKG_CONFIG = "true";
      };
  });

  # CRAN gargle 1.7.0 skips Application Default Credentials (ADC) files of type
  # `impersonated_service_account` (r-lib/gargle#266), so R cannot use the ADC
  # file that `gcloud auth application-default login
  # --impersonate-service-account` writes. Build r-lib/gargle#311, rebased onto
  # gargle main, from a fork until a CRAN release includes it. The ojoutils
  # flake carries the same override, so a shell holds one gargle; the
  # opi-shell-one-gargle check fails if the two drift apart.
  gargle = pkgs.rPackages.gargle.overrideAttrs (old: {
    name = "r-gargle-1.7.0.9000";
    version = "1.7.0.9000";
    src = pkgs.fetchFromGitHub {
      owner = "anthonyokc";
      repo = "gargle";
      rev = "2b1ce83eab81dbfde4133f1a0be1c5c3fb903ac9";
      hash = "sha256-O+Oak6ErQXGXpHdTBsdQ5mUBPIwsYMh6+8KjPX6XAh8=";
    };
  });
}
