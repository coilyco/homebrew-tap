class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.800.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.800.0/aos-darwin-arm64"
    sha256 "49a142d701448b52b4d141b5ad7c4afb441d4fec7562d19bed556fe9b3ef5c6d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.800.0/aoscompose-darwin-arm64"
      sha256 "49a142d701448b52b4d141b5ad7c4afb441d4fec7562d19bed556fe9b3ef5c6d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.800.0/aosguard-darwin-arm64"
      sha256 "e443732980b158ff204e6e3c7c7c4c2f40a7eb27602404a7a54f8319789710fd"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.800.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "98770f949f75db81cb4ee2a11a1728b836053d17c5442d617261b72970ac5e80"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.800.0/aos-linux-amd64"
      sha256 "263db54b55ec67e8e2a5ace4978e9275a221d18072b949b590014fa90d6a7e99"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.800.0/aoscompose-linux-amd64"
        sha256 "263db54b55ec67e8e2a5ace4978e9275a221d18072b949b590014fa90d6a7e99"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.800.0/aosguard-linux-amd64"
        sha256 "c58b4b7c581393bed7f92fb7f634fbeb089a60ee177df92148297b1009fe5da0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.800.0/treehouse-linux-amd64"
        sha256 "efd763f0659fb873f1de4c7e215bbd8e05991b22b9d7d1f665508e12357c014c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.800.0/aos-linux-arm64"
      sha256 "8f662bcf85f1c13d0d47654bebee97cee03631307b6b6ae5c267a0666688ffa1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.800.0/aoscompose-linux-arm64"
        sha256 "8f662bcf85f1c13d0d47654bebee97cee03631307b6b6ae5c267a0666688ffa1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.800.0/aosguard-linux-arm64"
        sha256 "1f0689370cf61a0dc25ec22cdd22bb0048ea8a055fdde68e8e6ffcb2b9e3b54f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.800.0/treehouse-linux-arm64"
        sha256 "3f55dc5fbcb7ae5dac0805a4d36dcc5627db46c18d7a7ab34f91162f130883a8"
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
