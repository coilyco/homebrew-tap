class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1131.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1131.0/aos-darwin-arm64"
    sha256 "14a31426adb53e6d35c7998a08fe255f3da0eead098db061751913e2fc8f1564"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1131.0/aoscompose-darwin-arm64"
      sha256 "14a31426adb53e6d35c7998a08fe255f3da0eead098db061751913e2fc8f1564"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1131.0/aosguard-darwin-arm64"
      sha256 "790457ad00fd4c3f9d31430d6ce8b1e0711c7c4f6ec72e1aa281b17bb8429b97"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1131.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "359b02838a7f47251f31f6e9a3f21aba8f2d974062bfd65db1910f55dbed4fc3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1131.0/aos-linux-amd64"
      sha256 "1d58f757d97c5b593b6a66c5d94c50714c59bfc86a522dd7c06ff78929911fe0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1131.0/aoscompose-linux-amd64"
        sha256 "1d58f757d97c5b593b6a66c5d94c50714c59bfc86a522dd7c06ff78929911fe0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1131.0/aosguard-linux-amd64"
        sha256 "72d53b580fd36eb981723090763e43a994cac67d4fa9a513f6636a628a6ebfec"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1131.0/treehouse-linux-amd64"
        sha256 "122e6c922cd8c2741de2e327e1406bd323228579333c7950785c80165329d92c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1131.0/aos-linux-arm64"
      sha256 "dc5156e967072d8a70ed3401cb193bf741398db82b7a9acdd9dcb25832481513"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1131.0/aoscompose-linux-arm64"
        sha256 "dc5156e967072d8a70ed3401cb193bf741398db82b7a9acdd9dcb25832481513"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1131.0/aosguard-linux-arm64"
        sha256 "311979bffc08ddaf63f1510fc4ebdf17163e780f9762f090054377b1fb7dd326"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1131.0/treehouse-linux-arm64"
        sha256 "7e7fd700abd1f1b15ecab0e9f28e63c5e60039c7e5b1c5d8a8ce6a960578830d"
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
