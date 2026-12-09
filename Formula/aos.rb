class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.777.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.777.0/aos-darwin-arm64"
    sha256 "42caec805bced8d19af34dae15d383fe339c19d16e507d56688fd834769f62c3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.777.0/aoscompose-darwin-arm64"
      sha256 "42caec805bced8d19af34dae15d383fe339c19d16e507d56688fd834769f62c3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.777.0/aosguard-darwin-arm64"
      sha256 "3f1fd60e1a9362c8525254e38ceceff402ea54a4e9a13a69cc685fd048280bf6"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.777.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "5558aae6352ca131a2ea658bf91eaf47eb25fa6aef33b0f79d78bc4cd2e13dc6"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.777.0/aos-linux-amd64"
      sha256 "b28188c19a28585240fc171ec60c362e07b861e2ad6541071867854c6ab93f54"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.777.0/aoscompose-linux-amd64"
        sha256 "b28188c19a28585240fc171ec60c362e07b861e2ad6541071867854c6ab93f54"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.777.0/aosguard-linux-amd64"
        sha256 "4a37f9e20e9c6d3e3fee81bc19ea1aa8fd505c36594a3accae35b84f8b38d30f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.777.0/treehouse-linux-amd64"
        sha256 "7d043f5ad4d7646a285384753fdec88e6a812dd9fe463d5a68472b33a993ab12"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.777.0/aos-linux-arm64"
      sha256 "bd390be8e877d2a738d1c0988f23d9f9b4ebf75c94d9e9b077855df5c0899629"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.777.0/aoscompose-linux-arm64"
        sha256 "bd390be8e877d2a738d1c0988f23d9f9b4ebf75c94d9e9b077855df5c0899629"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.777.0/aosguard-linux-arm64"
        sha256 "e4db53ccba1bf6f3b431a188b9f0fc4336ff86ab282a99ade0607a637eacb220"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.777.0/treehouse-linux-arm64"
        sha256 "c23676fc3c27235809782ade99cd6f527b0cb27e05a2444a6f548936f080e215"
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
