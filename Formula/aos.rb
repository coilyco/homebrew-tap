class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1206.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1206.0/aos-darwin-arm64"
    sha256 "ac90ab5bdf42fb4f57aac4723382abd0e68d1108e3b2d5effbd75bcd35578014"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1206.0/aoscompose-darwin-arm64"
      sha256 "ac90ab5bdf42fb4f57aac4723382abd0e68d1108e3b2d5effbd75bcd35578014"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1206.0/aosguard-darwin-arm64"
      sha256 "d786eb8c9955e02f8a601391ba1155e5d77949a0af295a838f5010b93114c434"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1206.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "53fa6b5d2381e2f8e7108e1c58359f58d012a7b9fdf30dee4d575ae727aa615b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1206.0/aos-linux-amd64"
      sha256 "c1544b5fe6c5a6e9b0bad1a883b31c87fae71db5444169ba01ba6cef83f4150a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1206.0/aoscompose-linux-amd64"
        sha256 "c1544b5fe6c5a6e9b0bad1a883b31c87fae71db5444169ba01ba6cef83f4150a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1206.0/aosguard-linux-amd64"
        sha256 "23a1b35df04994601f14454097bcb5e6f88abb9d9f88cc4fc5433faaa6d289c8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1206.0/treehouse-linux-amd64"
        sha256 "4ff5c17e2217277904a329e747768d7cfc26f6ad87c60f949351c0592d02da96"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1206.0/aos-linux-arm64"
      sha256 "62bfbc025ac7094393218647cb444899721e1e12f3740af1cf6507e2c7168866"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1206.0/aoscompose-linux-arm64"
        sha256 "62bfbc025ac7094393218647cb444899721e1e12f3740af1cf6507e2c7168866"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1206.0/aosguard-linux-arm64"
        sha256 "663d873088eb319726a42811276067f85151b1f42aaa862f84c3ae45cb8b17ee"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1206.0/treehouse-linux-arm64"
        sha256 "7c0e654129b940eb1b7c141a05437783dc85353809c021f4c80428979df8735f"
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
