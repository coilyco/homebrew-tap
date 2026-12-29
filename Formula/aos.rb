class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1171.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1171.0/aos-darwin-arm64"
    sha256 "8f265425526c175cdafdbcaae97b9297aa05e5e23b5b66136759e4f73f0d1e4f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1171.0/aoscompose-darwin-arm64"
      sha256 "8f265425526c175cdafdbcaae97b9297aa05e5e23b5b66136759e4f73f0d1e4f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1171.0/aosguard-darwin-arm64"
      sha256 "31cfdf28d10697c3cf222d1ac9a5c85c12b4e381da2c0d9e96d92510456671f3"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1171.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e4532593d028d33f6bb290cb9ac54137162526ab2aeddf9ea37151c52d6da004"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1171.0/aos-linux-amd64"
      sha256 "912bd5370023903eef77e51e7ac1014799232c2606497ea5d0121ac0809d01ce"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1171.0/aoscompose-linux-amd64"
        sha256 "912bd5370023903eef77e51e7ac1014799232c2606497ea5d0121ac0809d01ce"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1171.0/aosguard-linux-amd64"
        sha256 "cafd756654f63ef27b4d336c779ccbc42cef403a39c1ea30896ef5c7e37bd254"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1171.0/treehouse-linux-amd64"
        sha256 "ef5f5d0ce807b290d98f84d33d874086eb63a58492c7e04201054e68780b72d2"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1171.0/aos-linux-arm64"
      sha256 "1a6130bda533c2177b4183b5f061c1794ba37b73f9de7dfa868c4a873aa22e2c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1171.0/aoscompose-linux-arm64"
        sha256 "1a6130bda533c2177b4183b5f061c1794ba37b73f9de7dfa868c4a873aa22e2c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1171.0/aosguard-linux-arm64"
        sha256 "f4edd23195f5e6395a2600daac606fcba3fd928bc77acd7c0a566060dd5152f0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1171.0/treehouse-linux-arm64"
        sha256 "dafac4e386a8b761695a17b580d5894f9d675ecfba15c39ac80637660f560884"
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
