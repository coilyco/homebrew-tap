class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.945.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.945.0/aos-darwin-arm64"
    sha256 "eca3ecd1c96d129a51122af7df8a731df74b9d507816abf9ea959552f554a64a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.945.0/aoscompose-darwin-arm64"
      sha256 "eca3ecd1c96d129a51122af7df8a731df74b9d507816abf9ea959552f554a64a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.945.0/aosguard-darwin-arm64"
      sha256 "8c03379d9ca6ec99772e705884768221d6783cbd032db9f93083cca8a2677515"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.945.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "67b5078314fac294cb58421672dee828c9874e2a8a32e64612bfda8158f78fcf"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.945.0/aos-linux-amd64"
      sha256 "21fd639deab692b830a7c252ff0bcb6ee518ad817aec7e5cd63377a2a3d725d3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.945.0/aoscompose-linux-amd64"
        sha256 "21fd639deab692b830a7c252ff0bcb6ee518ad817aec7e5cd63377a2a3d725d3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.945.0/aosguard-linux-amd64"
        sha256 "2bcdd4ecb475dc72fc2eea8db88ff3a46bc954484adaebdfb7df52fcedbd761d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.945.0/treehouse-linux-amd64"
        sha256 "dacabd01a5a7cb03a2a2b25c37e65ad30e4e4189084b1818d37c8b609d3190c5"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.945.0/aos-linux-arm64"
      sha256 "df361ba83f802e97fc8db27af6256089deac85105555ef126888d33b83a34758"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.945.0/aoscompose-linux-arm64"
        sha256 "df361ba83f802e97fc8db27af6256089deac85105555ef126888d33b83a34758"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.945.0/aosguard-linux-arm64"
        sha256 "da73258597b7e4d08625050df7235783445c831c73bf41a99b6ba4cdd22d2f57"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.945.0/treehouse-linux-arm64"
        sha256 "c435c8c657ebd4b1f7935c4af29c6dbf8d3ec0e672dc8e7b8f12161f3095e3af"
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
