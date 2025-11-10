'use client';

import { SocialLinks, getSocialLinks, updateSocialLinks } from '@/lib/data/social-links';
import {
    Box,
    Button,
    Container,
    Flex,
    Heading,
    Input,
    Spinner,
    Text,
    VStack
} from '@chakra-ui/react';
import { useEffect, useState } from 'react';

const isValidUrl = (url: string | null | undefined): boolean => {
  if (!url || url.trim() === '') return true;

  try {
    const parsedUrl = new URL(url);
    return parsedUrl.protocol === 'http:' || parsedUrl.protocol === 'https:';
  } catch {
    return false;
  }
};

export default function ConfigurationPage() {
  const [socialLinks, setSocialLinks] = useState<SocialLinks>({
    discord: '',
    telegram: '',
    tiktok: '',
    youtube: '',
    twitch: '',
    instagram: ''
  });
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [successMessage, setSuccessMessage] = useState<string | null>(null);
  const [errorMessage, setErrorMessage] = useState<string | null>(null);
  const [validationErrors, setValidationErrors] = useState<Partial<Record<keyof SocialLinks, string>>>({});

  useEffect(() => {
    async function fetchSocialLinks() {
      try {
        const links = await getSocialLinks();
        if (links) {
          setSocialLinks({
            discord: links.discord || '',
            telegram: links.telegram || '',
            tiktok: links.tiktok || '',
            youtube: links.youtube || '',
            twitch: links.twitch || '',
            instagram: links.instagram || ''
          });
        }
      } catch (err) {
        setError(err instanceof Error ? err.message : 'Failed to fetch social links');
      } finally {
        setLoading(false);
      }
    }

    fetchSocialLinks();
  }, []);

  const handleInputChange = (field: keyof SocialLinks, value: string) => {
    setSocialLinks(prev => ({
      ...prev,
      [field]: value
    }));

    if (validationErrors[field]) {
      setValidationErrors(prev => {
        const newErrors = { ...prev };
        delete newErrors[field];
        return newErrors;
      });
    }
  };

  const handleSave = async () => {
    setSuccessMessage(null);
    setErrorMessage(null);

    const errors: Partial<Record<keyof SocialLinks, string>> = {};

    Object.keys(socialLinks).forEach((key) => {
      const field = key as keyof SocialLinks;
      const value = socialLinks[field];
      if (value && !isValidUrl(value)) {
        errors[field] = 'Please enter a valid URL (must start with http:// or https://)';
      }
    });

    if (Object.keys(errors).length > 0) {
      setValidationErrors(errors);
      setErrorMessage('Please fix validation errors before saving');
      setTimeout(() => setErrorMessage(null), 5000);
      return;
    }

    setValidationErrors({});
    setSaving(true);

    try {
      const result = await updateSocialLinks(socialLinks);

      if (result.success) {
        setSuccessMessage('Social links updated successfully!');
        setTimeout(() => setSuccessMessage(null), 3000);
      } else {
        setErrorMessage(result.error || 'Failed to update social links');
        setTimeout(() => setErrorMessage(null), 5000);
      }
    } catch (err) {
      setErrorMessage(err instanceof Error ? err.message : 'Failed to update social links');
      setTimeout(() => setErrorMessage(null), 5000);
    } finally {
      setSaving(false);
    }
  };

  if (loading) {
    return (
      <Flex justify="center" align="center" minH="400px">
        <VStack gap={4}>
          <Spinner size="lg" />
          <Text>Loading configuration...</Text>
        </VStack>
      </Flex>
    );
  }

  if (error) {
    return (
      <Flex justify="center" align="center" minH="400px">
        <VStack gap={4}>
          <Text color="red.500" fontSize="xl" fontWeight="semibold">
            Error loading configuration
          </Text>
          <Text color="gray.600" textAlign="center">
            {error}
          </Text>
        </VStack>
      </Flex>
    );
  }

  return (
    <Container maxW="3xl" py={8}>
      <VStack gap={4} align="stretch">
        <Box textAlign="center">
          <Heading size="lg" color="gray.700" mb={2}>
            Configuration
          </Heading>
          <Text color="gray.600" fontSize="md">
            Manage your social media links
          </Text>
        </Box>

        {successMessage && (
          <Box
            bg="green.50"
            borderWidth={1}
            borderColor="green.200"
            borderRadius="md"
            p={4}
          >
            <Text color="green.800" fontWeight="semibold">
              ✓ {successMessage}
            </Text>
          </Box>
        )}

        {errorMessage && (
          <Box
            bg="red.50"
            borderWidth={1}
            borderColor="red.200"
            borderRadius="md"
            p={4}
          >
            <Text color="red.800" fontWeight="semibold">
              ✗ {errorMessage}
            </Text>
          </Box>
        )}

        <Box
          borderWidth={1}
          borderRadius="lg"
          shadow="lg"
          bg="white"
          p={8}
        >
          <VStack gap={6} align="stretch">
            <Box>
              <Text fontWeight="semibold" mb={2}>Discord</Text>
              <Input
                placeholder="https://discord.gg/your-server"
                value={socialLinks.discord || ''}
                onChange={(e) => handleInputChange('discord', e.target.value)}
                size="lg"
                borderColor={validationErrors.discord ? 'red.300' : undefined}
              />
              {validationErrors.discord && (
                <Text color="red.500" fontSize="sm" mt={1}>
                  {validationErrors.discord}
                </Text>
              )}
            </Box>

            <Box>
              <Text fontWeight="semibold" mb={2}>Telegram</Text>
              <Input
                placeholder="https://t.me/your-channel"
                value={socialLinks.telegram || ''}
                onChange={(e) => handleInputChange('telegram', e.target.value)}
                size="lg"
                borderColor={validationErrors.telegram ? 'red.300' : undefined}
              />
              {validationErrors.telegram && (
                <Text color="red.500" fontSize="sm" mt={1}>
                  {validationErrors.telegram}
                </Text>
              )}
            </Box>

            <Box>
              <Text fontWeight="semibold" mb={2}>TikTok</Text>
              <Input
                placeholder="https://tiktok.com/@your-profile"
                value={socialLinks.tiktok || ''}
                onChange={(e) => handleInputChange('tiktok', e.target.value)}
                size="lg"
                borderColor={validationErrors.tiktok ? 'red.300' : undefined}
              />
              {validationErrors.tiktok && (
                <Text color="red.500" fontSize="sm" mt={1}>
                  {validationErrors.tiktok}
                </Text>
              )}
            </Box>

            <Box>
              <Text fontWeight="semibold" mb={2}>YouTube</Text>
              <Input
                placeholder="https://youtube.com/c/your-channel"
                value={socialLinks.youtube || ''}
                onChange={(e) => handleInputChange('youtube', e.target.value)}
                size="lg"
                borderColor={validationErrors.youtube ? 'red.300' : undefined}
              />
              {validationErrors.youtube && (
                <Text color="red.500" fontSize="sm" mt={1}>
                  {validationErrors.youtube}
                </Text>
              )}
            </Box>

            <Box>
              <Text fontWeight="semibold" mb={2}>Twitch</Text>
              <Input
                placeholder="https://twitch.tv/your-channel"
                value={socialLinks.twitch || ''}
                onChange={(e) => handleInputChange('twitch', e.target.value)}
                size="lg"
                borderColor={validationErrors.twitch ? 'red.300' : undefined}
              />
              {validationErrors.twitch && (
                <Text color="red.500" fontSize="sm" mt={1}>
                  {validationErrors.twitch}
                </Text>
              )}
            </Box>

            <Box>
              <Text fontWeight="semibold" mb={2}>Instagram</Text>
              <Input
                placeholder="https://instagram.com/your-profile"
                value={socialLinks.instagram || ''}
                onChange={(e) => handleInputChange('instagram', e.target.value)}
                size="lg"
                borderColor={validationErrors.instagram ? 'red.300' : undefined}
              />
              {validationErrors.instagram && (
                <Text color="red.500" fontSize="sm" mt={1}>
                  {validationErrors.instagram}
                </Text>
              )}
            </Box>

            <Box>
              <Button
                colorPalette="blue"
                size="lg"
                width="100%"
                onClick={handleSave}
                loading={saving}
              >
                Save Changes
              </Button>
            </Box>
          </VStack>
        </Box>

        <Box
          bg="blue.50"
          borderWidth={1}
          borderColor="blue.200"
          borderRadius="md"
          p={4}
        >
          <Text fontSize="sm" color="blue.800">
            <strong>Note:</strong> These social media links will be displayed on your storefront.
            Leave fields empty if you don&apos;t want to display a particular social media link.
          </Text>
        </Box>
      </VStack>
    </Container>
  );
}
