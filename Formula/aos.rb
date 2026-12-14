class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.876.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.876.0/aos-darwin-arm64"
    sha256 "168c02fef21e3879574ebbb09f320581cddb6eb9abbf5a77b66083267afa810f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.876.0/aoscompose-darwin-arm64"
      sha256 "168c02fef21e3879574ebbb09f320581cddb6eb9abbf5a77b66083267afa810f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.876.0/aosguard-darwin-arm64"
      sha256 "a217ac54f6600bcccd4a5112a29aeac2fad29f56f3281757aa38897f0a45d972"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.876.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f6c7f897aa8ce6941a10978615576303841623b86cff7c8be73bbcc7930edd52"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.876.0/aos-linux-amd64"
      sha256 "2f843c6b65dac462d62a87c8ef618e72bf154e546ef3a58a725ebbf10e9e012e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.876.0/aoscompose-linux-amd64"
        sha256 "2f843c6b65dac462d62a87c8ef618e72bf154e546ef3a58a725ebbf10e9e012e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.876.0/aosguard-linux-amd64"
        sha256 "dd2c446bfe3230df5bd21eb8136f02472f524e97b67af6a0e8fe036f8930d847"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.876.0/treehouse-linux-amd64"
        sha256 "2d7acdc55b0c07ad199790f11ccacbd8d1c04a097224d88340faf6e9f8401e82"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.876.0/aos-linux-arm64"
      sha256 "2bd31d3005312273e3a7802f8995da6b58e2b5ad70bed51bd76e9ccc29a1fd82"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.876.0/aoscompose-linux-arm64"
        sha256 "2bd31d3005312273e3a7802f8995da6b58e2b5ad70bed51bd76e9ccc29a1fd82"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.876.0/aosguard-linux-arm64"
        sha256 "e7a7af52c269a730a914cce1bcc09bf65ca0e350c842982074dd3eedac3fe24c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.876.0/treehouse-linux-arm64"
        sha256 "3b82f06b7e4d1202f2a30f036da0d45d192d4748687b89f49004ee4c292b7f91"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/treehouse to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("treehouse").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/treehouse"
    else
      resource("treehouse").stage { bin.install Dir["treehouse-*"].first => "treehouse" }
    end
    # aterm is the old name, kept for one release window (COI-3950).
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
