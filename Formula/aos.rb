class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1209.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1209.0/aos-darwin-arm64"
    sha256 "d85c6f6004c65ba1bfe89bebc50ba4a95ce2b11b716ccdc76e2f063da0b252eb"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1209.0/aoscompose-darwin-arm64"
      sha256 "d85c6f6004c65ba1bfe89bebc50ba4a95ce2b11b716ccdc76e2f063da0b252eb"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1209.0/aosguard-darwin-arm64"
      sha256 "a9acb131bc19b5fbd1ad45fa9723be631b320abe52b19c7ac43ed14a4acb6d3a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1209.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ea64dd0106c44f7337916f1ba1b68b6267588bdb28eda92ce4c28e54c9f14881"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1209.0/aos-linux-amd64"
      sha256 "3a7c8936d6e6280fe643829eaad570b0839f145944b830679b874cf01a3de456"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1209.0/aoscompose-linux-amd64"
        sha256 "3a7c8936d6e6280fe643829eaad570b0839f145944b830679b874cf01a3de456"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1209.0/aosguard-linux-amd64"
        sha256 "f7aa399147276a32e727e86577c4ac2ab2a69ec07c0c9a5643b550acde217481"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1209.0/treehouse-linux-amd64"
        sha256 "90e520f99a24c0dcb784c57439a8e6e5caa018c1f4d24d5554fbf6debc3d311e"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1209.0/aos-linux-arm64"
      sha256 "9b47935b8bbb9bed4a8878804462a88a1337084a3f99fc97224c258a66a9b19d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1209.0/aoscompose-linux-arm64"
        sha256 "9b47935b8bbb9bed4a8878804462a88a1337084a3f99fc97224c258a66a9b19d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1209.0/aosguard-linux-arm64"
        sha256 "a02aef8bd6b7589192b49570ebaac978849f3187af42fa15523cd78f6e8c30e8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1209.0/treehouse-linux-arm64"
        sha256 "880836c18d506eea6124a1ec5432d499a0081a2777c8e48b7018519f88324d6e"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
